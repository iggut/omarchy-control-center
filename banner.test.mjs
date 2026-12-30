import assert from "node:assert/strict"
import { execFileSync, spawnSync } from "node:child_process"
import { mkdirSync, mkdtempSync, readFileSync, readdirSync, rmSync, symlinkSync, writeFileSync } from "node:fs"
import { tmpdir } from "node:os"
import { join } from "node:path"
import test from "node:test"
import { fileURLToPath } from "node:url"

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

test("the optional player builds and loads from a private install", { skip: !hasPlayerTools }, t => {
  const root = mkdtempSync(join(tmpdir(), "banner-player-"))
  t.after(() => rmSync(root, { recursive: true, force: true }))
  const env = { ...process.env, HOME: root, DESTDIR: "", QT_QPA_PLATFORM: "offscreen" }
  execFileSync(build, [], { env })
  const testFile = join(root, "load.qml")
  writeFileSync(testFile, `
    import QtQuick
    Item {
      Component.onCompleted: {
        const player = Qt.createComponent(".local/lib/omarchy-control-center/banner-v1/Player.qml")
        const url = "file:///1-2-3-4.mp4"
        const item = player.status === Component.Ready ? player.createObject(this, { clipUrl: url }) : null
        if (!item) console.error(player.errorString())
        Qt.callLater(() => Qt.exit(item && item.clipUrl.toString() === url ? 0 : 1))
      }
    }`)
  const bin = execFileSync("pkg-config", ["--variable=bindir", "Qt6Core"], { encoding: "utf8" }).trim()
  execFileSync(join(bin, "qml"), [testFile], { env, timeout: 10000 })
})
