import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import vm from "node:vm"

const source = readFileSync(new URL("./Glyphs.js", import.meta.url), "utf8")
  .replace(/^\.pragma library\s*/, "")
const context = {}
vm.createContext(context)
vm.runInContext(source, context)

const code = (value) => value.codePointAt(0)

// Every exported glyph must be one code point, so QML never gets a lone
// surrogate from a malformed escape.
for (const [name, value] of Object.entries(context)) {
  if (typeof value !== "string") continue
  assert.equal([...value].length, 1, `${name} must be a single glyph`)
  assert.ok(code(value) >= 0xE000, `${name} must be in the icon range`)
}
for (const name of ["batteryLevels", "batteryChargingLevels"]) {
  for (const value of context[name]) {
    assert.equal([...value].length, 1, `${name} entry must be a single glyph`)
  }
}

// Codepoints Omarchy's bar widgets, indicators and default menu use.
const omarchy = {
  wifi0: 0xF092F,
  wifi1: 0xF091F,
  wifi2: 0xF0922,
  wifi3: 0xF0925,
  wifi4: 0xF0928,
  wifiOff: 0xF092E,
  ethernet: 0xF0200,
  ethernetOff: 0xF0202,
  volumeHigh: 0xF028,
  volumeMedium: 0xF027,
  volumeLow: 0xF026,
  volumeOff: 0xEEE8,
  bluetooth: 0xF00AF,
  bluetoothOff: 0xF00B2,
  bluetoothConnected: 0xF00B1,
  monitor: 0xF0379,
  monitorMultiple: 0xF037A,
  brightness: 0xF0379,
  night: 0xF050E,
  coffee: 0xEF59,
  bell: 0xF009B,
  bellOff: 0xF009B,
  wallpaper: 0xF03E,
  image: 0xF03E,
  cog: 0xE615,
  lock: 0xF023,
  sleep: 0xF04B2,
  logout: 0xF0343,
  restart: 0xF0709,
  power: 0xF0425,
  refresh: 0xF021,
  leaf: 0xF032A,
  gauge: 0xF029A,
  speedometer: 0xF04C5,
  battery: 0xF0079,
  palette: 0xF03D8,
  theme: 0xF0E0C,
  window: 0xF05B2,
  windowGaps: 0xE62A,
  cornersRounded: 0xF0607,
  cornersSharp: 0xF0763,
  windowOpaque: 0xF0764,
  windowTransparent: 0xF0763,
  windowGlassy: 0xF00B5,
  layout: 0xF10AC,
  layoutTiling: 0xF14FB,
  layoutFloating: 0xF0536,
  layoutScrolling: 0xF0765,
  animations: 0xF05D8,
  topBar: 0xF035C,
  dock: 0xF10A9
}
for (const [name, expected] of Object.entries(omarchy)) {
  assert.equal(code(context[name]), expected, `${name} should match Omarchy's default glyph`)
}

// Weather glyphs live in the weather block of the Nerd Font that
// omarchy-weather-icon prints.
for (const name of ["weather", "weatherSunny", "weatherCloudy", "weatherNight"]) {
  assert.ok(code(context[name]) >= 0xE300 && code(context[name]) <= 0xE3FF, `${name} must be a weather glyph`)
}

assert.deepEqual(JSON.parse(JSON.stringify(context.batteryLevels)),
  ["\u{F007A}", "\u{F007B}", "\u{F007C}", "\u{F007D}", "\u{F007E}", "\u{F007F}", "\u{F0080}", "\u{F0081}", "\u{F0082}", "\u{F0079}"])
assert.deepEqual(JSON.parse(JSON.stringify(context.batteryChargingLevels)),
  ["\u{F089C}", "\u{F0086}", "\u{F0087}", "\u{F0088}", "\u{F089D}", "\u{F0089}", "\u{F089E}", "\u{F008A}", "\u{F008B}", "\u{F0085}"])

assert.equal(context.batteryGlyph(55, false, false), context.batteryLevels[5])
assert.equal(context.batteryGlyph(55, true, false), context.batteryChargingLevels[5])
assert.equal(context.batteryGlyph(100, false, false), context.batteryLevels[9])
assert.equal(context.batteryGlyph(42, false, true), context.batteryChargingLevels[9])
assert.equal(context.batteryGlyph(0, false, false), context.batteryLevels[0])
assert.equal(context.batteryGlyph(130, false, false), context.batteryLevels[9])

console.log("glyphs.test.mjs ok")
