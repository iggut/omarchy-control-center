import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import vm from "node:vm"

function load(file) {
  const source = readFileSync(new URL(file, import.meta.url), "utf8")
    .replace(/^\.pragma library\s*/, "")
  const context = {}
  vm.createContext(context)
  vm.runInContext(source, context)
  return context
}

const Sanitize = load("./Sanitize.js")
const Weather = load("./Weather.js")
const plain = Sanitize.plain

const wttr = {
  current_condition: [{
    temp_C: "21", temp_F: "70", FeelsLikeC: "20", FeelsLikeF: "68",
    humidity: "54", uvIndex: "5", precipMM: "0.2", precipInches: "0.01",
    pressure: "1014", pressureInches: "30", visibility: "10", visibilityMiles: "6",
    windspeedKmph: "12", windspeedMiles: "7", winddir16Point: "NE",
    weatherCode: "116", weatherDesc: [{ value: "<b>Partly cloudy</b> " }],
    cloudcover: "40", observation_time: "09:15 AM"
  }],
  nearest_area: [{
    areaName: [{ value: "Testville" }], country: [{ value: "Testland" }],
    latitude: "45.450", longitude: "-73.300"
  }],
  weather: [{
    date: "2026-12-20", maxtempC: "22", mintempC: "12", maxtempF: "72", mintempF: "54", uvIndex: "5",
    astronomy: [{ sunrise: "07:30 AM", sunset: "04:15 PM", moon_phase: "Waxing Gibbous", moon_illumination: "78" }],
    hourly: [
      { time: "0", tempC: "12", tempF: "54", weatherCode: "113", chanceofrain: "0", chanceofsnow: "0", windspeedKmph: "4", precipMM: "0.0" },
      { time: "300", tempC: "12", tempF: "54", weatherCode: "113", chanceofrain: "0", chanceofsnow: "0", windspeedKmph: "4", precipMM: "0.0" },
      { time: "1200", tempC: "21", tempF: "70", weatherCode: "116", chanceofrain: "35", chanceofsnow: "0", windspeedKmph: "12", precipMM: "0.2" },
      { time: "1500", tempC: "22", tempF: "72", weatherCode: "116", chanceofrain: "45", chanceofsnow: "0", windspeedKmph: "14", precipMM: "0.4" }
    ]
  }, {
    date: "2026-12-21", maxtempC: "18", mintempC: "9", maxtempF: "64", mintempF: "48", uvIndex: "3",
    astronomy: [{ sunrise: "07:31 AM", sunset: "04:16 PM" }],
    hourly: [
      { time: "1200", tempC: "18", tempF: "64", weatherCode: "296", chanceofrain: "60", windspeedKmph: "18", precipMM: "1.2" }
    ]
  }],
  bad: "ignored"
}
const wttrText = JSON.stringify(wttr).replace("Testville", "Test<ville>")

const report = Weather.parseWttr(wttrText, plain)
assert.ok(report)
assert.equal(report.place, "Testville")
assert.equal(report.country, "Testland")
assert.equal(report.latitude, 45.45)
assert.equal(report.longitude, -73.3)
assert.equal(report.updated, "09:15 AM")
assert.equal(report.current.tempC, 21)
assert.equal(report.current.feelsC, 20)
assert.equal(report.current.condition, "bPartly cloudy/b")
assert.equal(report.current.windDir, "NE")
assert.equal(report.current.precipIn, 0.01)
assert.equal(report.today.sunrise, "07:30 AM")
assert.equal(report.today.moonPhase, "Waxing Gibbous")
assert.equal(report.hourly.length, 4)
assert.notEqual(report.hourly[0].glyph, report.hourly[2].glyph) // night clear vs day partly cloudy
assert.equal(report.hourly[2].chanceRain, 35)
assert.equal(report.days.length, 2)
assert.equal(report.days[0].maxC, 22)
assert.equal(report.days[0].chanceRain, 45)
assert.equal(report.days[0].precipMM, 0.6)
assert.equal(report.days[1].glyph, Weather.iconForCode(296, false))

assert.equal(Weather.parseWttr("", plain), null)
assert.equal(Weather.parseWttr("not json", plain), null)
assert.equal(Weather.parseWttr("{}", plain), null)
assert.equal(Weather.parseWttr("x".repeat(250001), plain), null)

const markdown = JSON.stringify({
  current_condition: [{ temp_C: "1", temp_F: "34", weatherDesc: [{ value: "<script>x</script> rain" }], weatherCode: "113" }],
  nearest_area: [{ areaName: [{ value: "A&B" }], country: [{ value: "C" }], latitude: "200", longitude: "10" }],
  weather: []
})
const cleaned = Weather.parseWttr(markdown, plain)
assert.equal(cleaned.current.condition, "scriptx/script rain")
assert.equal(cleaned.place, "AB")
assert.equal(cleaned.latitude, null) // out-of-range coordinates are dropped

const openMeteo = {
  daily: {
    time: ["2026-12-20", "2026-12-21", "2026-12-22", "2026-12-23", "2026-12-24", "2026-12-25"],
    weather_code: [73, 73, 3, 63, 73, 0],
    temperature_2m_max: [-1.8, -0.9, -1.2, 3.7, 14.4, 5],
    temperature_2m_min: [-7.5, -5.0, -5.6, -5.3, 1.7, 0],
    sunrise: ["2026-12-20T07:30", "2026-12-21T07:30", "2026-12-22T07:31", "2026-12-23T07:31", "2026-12-24T07:31", "2026-12-25T07:32"],
    sunset: ["2026-12-20T16:12", "2026-12-21T16:13", "2026-12-22T16:13", "2026-12-23T16:14", "2026-12-24T16:14", "2026-12-25T16:15"],
    uv_index_max: [1.6, 1.75, 1.85, 2.0, 0.25, 1.0],
    precipitation_sum: [1.47, 3.4, 0, 9.1, 19.7, 0],
    precipitation_probability_max: [38, 79, 2, 91, 96, 5],
    wind_speed_10m_max: [12, 18.3, 13, 19.7, 45.7, 8]
  }
}
const parsedMeteo = Weather.parseOpenMeteo(JSON.stringify(openMeteo), plain)
assert.ok(parsedMeteo)
assert.equal(parsedMeteo.days.length, 5)
assert.equal(parsedMeteo.days[0].date, "2026-12-20")
assert.equal(parsedMeteo.days[0].maxC, -2)
assert.equal(parsedMeteo.days[0].minC, -7)
assert.equal(parsedMeteo.days[0].maxF, 29)
assert.equal(parsedMeteo.days[0].chanceRain, 38)
assert.equal(parsedMeteo.days[0].sunrise, "07:30")
assert.equal(Weather.parseOpenMeteo("{}", plain), null)
assert.equal(Weather.parseOpenMeteo("[]", plain), null)
assert.equal(Weather.parseOpenMeteo("x".repeat(200001), plain), null)

assert.deepEqual(JSON.parse(JSON.stringify(Weather.parseLocationFile('{"name":"Malibu","latitude":34.025,"longitude":-118.78,"country":"us"}', plain))),
  { name: "Malibu", latitude: 34.025, longitude: -118.78, country: "US" })
assert.deepEqual(JSON.parse(JSON.stringify(Weather.parseLocationFile('{"name":"X","latitude":999,"longitude":0}', plain))),
  { name: "X", latitude: null, longitude: null, country: "" })
assert.deepEqual(JSON.parse(JSON.stringify(Weather.parseLocationFile("bad", plain))),
  { name: "", latitude: null, longitude: null, country: "" })

assert.equal(Weather.shouldUseImperial("", "en_US.UTF-8", "Canada"), false)
assert.equal(Weather.shouldUseImperial("", "en_US.UTF-8", "United States"), true)
assert.equal(Weather.shouldUseImperial("", "fr_CA.UTF-8", ""), false)
assert.equal(Weather.shouldUseImperial("metric", "en_US.UTF-8", "United States"), false)
assert.equal(Weather.shouldUseImperial("imperial", "fr_CA.UTF-8", "Canada"), true)
assert.equal(Weather.clockMinutes("07:31 AM"), 451)
assert.equal(Weather.clockMinutes("12:05 AM"), 5)
assert.equal(Weather.clockMinutes("12:05 PM"), 725)
assert.equal(Weather.isNightAt(0, "07:30 AM", "04:15 PM"), true)
assert.equal(Weather.isNightAt(1200, "07:30 AM", "04:15 PM"), false)

console.log("weather.test.mjs ok")
