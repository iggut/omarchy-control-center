import assert from "node:assert/strict"
import { readFileSync, readdirSync, statSync } from "node:fs"
import { join } from "node:path"

// Every string a QML file asks for must exist in the English catalog, and the
// keys assembled at runtime ("tab." + id, "shortcut." + id, "profile." + id)
// must exist for every id the panel can produce.
const root = new URL(".", import.meta.url).pathname
const catalog = JSON.parse(readFileSync(join(root, "i18n/en.json"), "utf8"))

const files = []
function walk(dir) {
  for (const entry of readdirSync(dir)) {
    if (entry === ".git" || entry === "node_modules" || entry.startsWith(".")) continue
    const path = join(dir, entry)
    if (statSync(path).isDirectory()) walk(path)
    else if (path.endsWith(".qml")) files.push(path)
  }
}
walk(root)

const used = new Set()
const dynamic = new Set()
for (const file of files) {
  const source = readFileSync(file, "utf8")
  for (const match of source.matchAll(/\b(?:t|tn)\(\s*"([^"]+)"(?!\s*\+)/g)) used.add(match[1])
  for (const match of source.matchAll(/\b(?:t|tn)\(\s*"([^"]+)"\s*\+/g)) dynamic.add(match[1])
}

const families = {
  "session.note.": ["lock", "shell", "suspend", "logout", "reboot", "shutdown"],
  "tab.": ["home", "audio", "network", "bluetooth", "notifications", "power", "appearance", "session"],
  "shortcut.": ["wifi", "bluetooth", "nightlight", "dnd", "caffeine", "audio", "appearance", "power", "session", "media", "weather", "time", "display"],
  "profile.": ["power-saver", "balanced", "performance"]
}

for (const key of used) {
  assert.notEqual(catalog[key], undefined, `missing i18n key: ${key}`)
}
for (const prefix of dynamic) {
  assert.ok(families[prefix], `dynamic i18n prefix without a family: ${prefix}`)
  for (const id of families[prefix]) {
    assert.notEqual(catalog[prefix + id], undefined, `missing i18n key: ${prefix}${id}`)
  }
}

console.log("i18n.test.mjs ok (" + used.size + " static keys, " + dynamic.size + " dynamic families)")
