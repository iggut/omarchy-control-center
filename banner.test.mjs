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
