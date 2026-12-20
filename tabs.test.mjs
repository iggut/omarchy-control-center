import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import vm from "node:vm"

const source = readFileSync(new URL("./Tabs.js", import.meta.url), "utf8")
  .replace(/^\.pragma library\s*/, "")
const context = {}
vm.createContext(context)
vm.runInContext(source, context)

// Values cross the vm realm as its own Array prototypes, which
// deepStrictEqual rejects; compare their plain JSON shape instead.
const plain = (value) => JSON.parse(JSON.stringify(value))

assert.deepEqual(plain(context.normalizeOrder([], ["home", "media", "audio"])), ["home", "media", "audio"])
assert.deepEqual(plain(context.normalizeOrder(["audio", "home"], ["home", "media", "audio"])), ["audio", "home", "media"])
assert.deepEqual(plain(context.normalizeOrder(["bogus", "audio", "audio"], ["home", "audio"])), ["audio", "home"])
assert.deepEqual(plain(context.normalizeOrder(null, ["home", "audio"])), ["home", "audio"])
assert.deepEqual(plain(context.normalizeOrder(["home"], [])), [])

assert.deepEqual(plain(context.moveId(["a", "b", "c", "d"], 0, 2)), ["b", "c", "a", "d"])
assert.deepEqual(plain(context.moveId(["a", "b", "c", "d"], 3, 1)), ["a", "d", "b", "c"])
assert.deepEqual(plain(context.moveId(["a", "b"], 0, 0)), ["a", "b"])
assert.deepEqual(plain(context.moveId(["a", "b"], 0, 5)), ["a", "b"])
assert.deepEqual(plain(context.moveId(["a", "b"], -1, 1)), ["a", "b"])

assert.deepEqual(plain(context.parseOrder('["media","home"]')), ["media", "home"])
assert.deepEqual(plain(context.parseOrder('{"order":["home"]}')), [])
assert.deepEqual(plain(context.parseOrder('not json')), [])
assert.deepEqual(plain(context.parseOrder('["home",5,"home","","x"]')), ["home", "x"])
const many = JSON.stringify(Array.from({ length: 40 }, (_, i) => "t" + i))
assert.equal(context.parseOrder(many).length, 32)
assert.deepEqual(plain(context.parseOrder("x".repeat(2001))), [])

console.log("tabs.test.mjs ok")
