import assert from "node:assert/strict"
import { execFileSync, spawnSync } from "node:child_process"
import { mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, statSync, symlinkSync, utimesSync, writeFileSync } from "node:fs"
import { tmpdir } from "node:os"
import { join } from "node:path"
import test from "node:test"
import { fileURLToPath, pathToFileURL } from "node:url"

const resolveBanner = fileURLToPath(new URL("./tools/banner-source", import.meta.url))
const helper = fileURLToPath(new URL("./tools/prepare-banner", import.meta.url))
const hasVideoTools = ["ffmpeg", "ffprobe"].every(name => spawnSync(name, ["-version"]).status === 0)

test("prepare a silent, bounded loop for the linked wallpaper", { skip: !hasVideoTools }, t => {
  const root = mkdtempSync(join(tmpdir(), "control-center-"))
  t.after(() => rmSync(root, { recursive: true, force: true }))
  const cache = join(root, "cache space")
  const banners = join(cache, "omarchy/control-center/banners")
  const still = join(root, "-night #1.webp")
  const video = join(root, "loops/-night #1.mp4")
  mkdirSync(join(root, "omarchy/current"), { recursive: true })
  mkdirSync(join(root, "loops"))
  writeFileSync(still, "poster")
  symlinkSync(still, join(root, "omarchy/current/background"))
  const prepare = () => execFileSync(helper, [], {
    env: { ...process.env, XDG_CACHE_HOME: cache, XDG_STATE_HOME: root },
    stdio: "pipe", encoding: "utf8"
  })
  prepare()
  assert.deepEqual(readdirSync(banners), [])

  execFileSync("ffmpeg", ["-loglevel", "error", "-f", "lavfi", "-i", "color=size=160x90:rate=60",
    "-f", "lavfi", "-i", "anullsrc", "-t", "0.5", "-c:v", "mpeg4", "-c:a", "aac", video])
  const lookup = (...args) => execFileSync(resolveBanner, args, {
    env: { ...process.env, XDG_CACHE_HOME: cache }, encoding: "utf8"
  })
  lookup("--optimize", still, pathToFileURL(video).href)
  assert.deepEqual(JSON.parse(lookup(still)), {
    poster: pathToFileURL(still).href, video: pathToFileURL(video).href, optimize: false
  })
  // Manual preparation can still override the automatic size threshold.
  prepare()
  const key = execFileSync("stat", ["-Lc", "%d-%i-%s-%Y", "--", still], { encoding: "utf8" }).trim()
  assert.equal(readFileSync(join(banners, key + ".ready"), "utf8"), "1\n")
  const { streams } = JSON.parse(execFileSync("ffprobe", ["-v", "error", "-of", "json",
    "-show_streams", join(banners, key + ".mp4")]))
  assert.equal(streams.length, 1)
  const [stream] = streams
  assert.equal(stream.codec_name, "h264")
  assert.deepEqual([stream.width, stream.height], [960, 360])
  assert.equal(stream.r_frame_rate, "30/1")
  assert.match(prepare(), /Cached/)
})

const build = fileURLToPath(new URL("./tools/build-banner-player", import.meta.url))
const hasPlayerTools = spawnSync("pkg-config", ["--exists", "Qt6Quick", "Qt6OpenGL", "mpv"]).status === 0
  && spawnSync("c++", ["--version"]).status === 0

test("the native player builds once and loads from a fresh private install", { skip: !hasPlayerTools }, t => {
  const root = mkdtempSync(join(tmpdir(), "banner-player-"))
  t.after(() => rmSync(root, { recursive: true, force: true }))
  const env = { ...process.env, HOME: root, DESTDIR: "", QT_QPA_PLATFORM: "offscreen" }
  const run = () => execFileSync(build, [], { env, encoding: "utf8" }).trim()
  const key = run()
  assert.match(key, /^[a-f0-9]{64}$/)
  const lib = join(root, ".local/lib/omarchy-control-center", key, "Native/libccbanner.so")
  const installed = statSync(lib)
  assert.equal(run(), key)
  assert.equal(statSync(lib).ino, installed.ino)
  const testFile = join(root, "load.qml")
  writeFileSync(testFile, `
    import QtQuick
    Item {
      Component.onCompleted: {
        const player = Qt.createComponent(".local/lib/omarchy-control-center/${key}/Player.qml")
        const url = "file:///1-2-3-4.mp4"
        const item = player.status === Component.Ready ? player.createObject(this, { clipUrl: url }) : null
        if (!item) console.error(player.errorString())
        Qt.callLater(() => Qt.exit(item && item.clipUrl.toString() === url ? 0 : 1))
      }
    }`)
  const bin = execFileSync("pkg-config", ["--variable=bindir", "Qt6Core"], { encoding: "utf8" }).trim()
  execFileSync(join(bin, "qml"), [testFile], { env, timeout: 10000 })
})

test("fresh install resolves a companion, direct video and still without setup", { skip: !hasVideoTools }, t => {
  const home = mkdtempSync(join(tmpdir(), "fresh banner-"))
  t.after(() => rmSync(home, { recursive: true, force: true }))
  const env = { ...process.env, HOME: home, XDG_CACHE_HOME: join(home, "cache") }
  const run = (...args) => execFileSync(resolveBanner, args, { env, encoding: "utf8" })
  const resolve = path => JSON.parse(run(path))
  const still = join(home, "-earth #1%.webp")
  const link = join(home, "background")
  const video = join(home, "loops/-earth #1%.mp4")
  const cache = join(env.XDG_CACHE_HOME, "omarchy/control-center/banners")
  mkdirSync(join(home, "loops"))
  writeFileSync(still, "poster")
  symlinkSync(still, link)
  assert.deepEqual(resolve(link), { poster: pathToFileURL(still).href, video: "", optimize: false })
  execFileSync("ffmpeg", ["-loglevel", "error", "-f", "lavfi", "-i", "color=size=1280x720:rate=24",
    "-t", "0.5", "-threads", "2", "-c:v", "libx264", video])
  const initial = resolve(link)
  assert.equal(initial.video, pathToFileURL(video).href)
  assert.equal(initial.optimize, true)
  run("--optimize", link, "file:///wrong.mp4")
  assert.deepEqual(resolve(link), initial)
  run("--optimize", link, initial.video)
  const prepared = resolve(link)
  assert.equal(prepared.optimize, false)
  assert.equal(fileURLToPath(prepared.video).startsWith(cache + "/"), true)
  const stat = statSync(fileURLToPath(prepared.video))
  const replacement = new Date(stat.mtimeMs + 2000)
  utimesSync(video, replacement, replacement)
  assert.deepEqual(resolve(link), initial)
  const direct = resolve(video)
  assert.equal(direct.video, initial.video)
  assert.match(direct.poster, /poster-.*\.jpg$/)
  assert.ok(statSync(fileURLToPath(direct.poster)).size > 0)
  assert.deepEqual(resolve("https://example.org/movie.mp4"), { poster: "", video: "", optimize: false })
})
