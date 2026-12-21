import assert from "node:assert/strict"
import { existsSync, lstatSync, readFileSync } from "node:fs"

const manifest = JSON.parse(readFileSync(new URL("./manifest.json", import.meta.url), "utf8"))

assert.equal(manifest.schemaVersion, 1)
assert.match(manifest.id, /^[a-z0-9][a-z0-9._-]*$/)
assert.equal(manifest.id.startsWith("omarchy."), false)
assert.ok(manifest.id.includes("."))
assert.equal(manifest.license, "MIT")
for (const field of ["name", "version", "author", "description", "license"]) {
  assert.equal(typeof manifest[field], "string")
  assert.ok(manifest[field].trim().length > 0, `manifest.${field} is empty`)
}
assert.deepEqual(manifest.kinds, ["bar-widget"])
assert.equal(manifest.entryPoints.barWidget, "BarWidget.qml")
assert.ok(existsSync(new URL("./" + manifest.entryPoints.barWidget, import.meta.url)))
assert.ok(["left", "centerBegin", "center", "centerEnd", "tray", "right"].includes(manifest.barWidget.defaultSection))

const license = readFileSync(new URL("./LICENSE", import.meta.url), "utf8")
assert.match(license, /^MIT License\b/)

const readme = readFileSync(new URL("./README.md", import.meta.url), "utf8")
for (const heading of ["Install", "Dependencies", "Remove", "License"]) {
  assert.match(readme, new RegExp(`^## ${heading}$`, "m"), `README missing ## ${heading}`)
}
assert.equal(/^This repository is private/m.test(readme), false)
assert.equal(/\bgit\s+clone\b/.test(readme), false)

const preview = readFileSync(new URL("./preview.png", import.meta.url))
assert.equal(preview.subarray(0, 8).toString("hex"), "89504e470d0a1a0a")
const width = preview.readUInt32BE(16)
const height = preview.readUInt32BE(20)
assert.ok(width > 0 && height > 0)
assert.ok(width * height <= 40_000_000, "preview exceeds 40 megapixels")
assert.ok(preview.length <= 50 * 1024 * 1024, "preview exceeds 50 MB")

assert.equal(lstatSync(new URL("./preview.png", import.meta.url)).isSymbolicLink(), false)
console.log("marketplace.test.mjs ok")
