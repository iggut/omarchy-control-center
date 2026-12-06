import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import vm from "node:vm"

const source = readFileSync(new URL("./Sanitize.js", import.meta.url), "utf8")
  .replace(/^\.pragma library\s*/, "")
const context = {}
vm.createContext(context)
vm.runInContext(source, context)

const markup = '<img src="https://example.invalid/tracker">'
const cleaned = context.plain(markup, 160)
assert.equal(cleaned.includes("<"), false)
assert.equal(cleaned.includes(">"), false)
assert.equal(cleaned.includes("img"), true)
assert.equal(cleaned.includes("https://example.invalid/tracker"), true)

assert.equal(context.plain("&lt;img src=x&gt;").includes("<"), false)
assert.equal(context.plain("&lt;img src=x&gt;").includes("&"), false)
assert.equal(context.plain("Chambly  ·  Temp -1°C"), "Chambly · Temp -1°C")
assert.equal(context.plain("  spaced \n name  "), "spaced name")
assert.equal(context.plain("abcdef", 3), "abc")
assert.equal(context.plain(null), "")
assert.equal(context.plain(undefined), "")
assert.equal(context.plain("a\u0000b\u0007c"), "abc")

console.log("sanitize.test.mjs ok")
