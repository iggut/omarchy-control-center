import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import vm from "node:vm"
import test from "node:test"

const source = readFileSync(new URL("./components/Commands.js", import.meta.url), "utf8")
const { search } = vm.runInNewContext(source.replace(/^\.pragma library\s*/, "") + "\n;({search})")
const entries = [
  { title: "Network", aliases: "wi-fi ethernet wireless" },
  { title: "Toggle Wi-Fi" },
  { title: "Audio", aliases: "volume" },
  { title: "Volume", minimum: 0, aliases: "sound" },
  { title: "Brightness", minimum: 1, aliases: "display" }
]
const names = text => Array.from(search(entries, text), row => row.item.title)

test("palette ranks titles ahead of aliases and preserves order for ties", () => {
  assert.deepEqual(names(""), ["Network", "Toggle Wi-Fi", "Audio"])
  assert.deepEqual(names("  Wi‑FI "), ["Toggle Wi-Fi", "Network"])
  assert.deepEqual(names("WIRE   net"), ["Network"])
  assert.deepEqual(names("volume"), ["Audio"])
  assert.deepEqual(names("random"), [])
})
test("level commands require a valid percentage and an applicable control", () => {
  assert.deepEqual(names("vol 0"), ["Volume"])
  assert.equal(search(entries, "Sound 35%")[0].value, 35)
  assert.equal(search(entries, "brightness 100")[0].value, 100)
  for (const input of ["brightness 0", "volume -1", "vol 101", "vol 3.5", "vol 10 20",
    "volume 10% extra", "wifi 1", "100", "volume 20;echo", "volume <i>"]) {
    assert.deepEqual(names(input), [], input)
  }
})
