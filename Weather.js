.pragma library

// Weather data helpers for the control center. wttr.in's j1 response carries
// current conditions, today's hourly slots and a three-day outlook; an
// Open-Meteo daily response extends the outlook to five days. Parsers cap
// every payload and run text through the caller's Sanitize.plain.

function cleanText(value, max, sanitizer) {
  if (typeof sanitizer === "function") return sanitizer(value, max)
  var text = String(value === undefined || value === null ? "" : value)
  text = text.replace(/[<\u0026>]/g, "").replace(/\s+/g, " ").replace(/^\s+|\s+$/g, "")
  return max && text.length > max ? text.slice(0, max) : text
}

function num(value) {
  if (value === undefined || value === null || value === "") return null
  var n = parseFloat(String(value))
  return isFinite(n) ? n : null
}

function int(value, fallback) {
  var n = parseInt(String(value === undefined || value === null ? "" : value), 10)
  return isFinite(n) ? n : (fallback || 0)
}

function firstValue(value) {
  if (Array.isArray(value)) {
    var first = value[0]
    if (first && typeof first === "object") return first.value
    return first
  }
  return value
}

function rounded(value, digits) {
  var n = num(value)
  if (n === null) return null
  var factor = Math.pow(10, digits || 0)
  return Math.round(n * factor) / factor
}

function celsiusToFahrenheit(value) {
  var n = num(value)
  return n === null ? null : rounded(n * 9 / 5 + 32, 1)
}

// ---- location ---------------------------------------------------------

// weather.json holds {"name": ..., "latitude": ..., "longitude": ...,
// "country": ...} (see omarchy-weather-location). Missing or malformed means
// the location is auto-detected.
function parseLocationFile(raw, sanitizer) {
  var unset = { name: "", latitude: null, longitude: null, country: "" }
  var text = String(raw === undefined || raw === null ? "" : raw)
  if (text === "" || text.length > 2000) return unset
  try {
    var data = JSON.parse(text)
    if (!data || typeof data !== "object") return unset
    var latitude = num(data.latitude)
    var longitude = num(data.longitude)
    var hasCoordinates = latitude !== null && longitude !== null
      && Math.abs(latitude) <= 90 && Math.abs(longitude) <= 180
    var code = String(data.country || "").replace(/^\s+|\s+$/g, "").toUpperCase()
    return {
      name: cleanText(typeof data.name === "string" ? data.name : "", 64, sanitizer),
      latitude: hasCoordinates ? latitude : null,
      longitude: hasCoordinates ? longitude : null,
      country: /^[A-Z]{2}$/.test(code) ? code : ""
    }
  } catch (e) {
    return unset
  }
}

function normalizedUnit(value) {
  return String(value || "").replace(/^\s+|\s+$/g, "").toLowerCase()
}

function localeUsesImperial(localeName) {
  var name = String(localeName || "").replace(".", "_")
  return /^[a-z]{2,3}[_-](US|LR|MM)($|[_.-])/i.test(name) || /^my($|[_.-])/i.test(name)
}

function countryUsesImperial(countryName) {
  var country = String(countryName || "").replace(/^\s+|\s+$/g, "").replace(/[._-]+/g, " ").toLowerCase()
  if (!country) return null
  if (country === "us" || country === "usa" || country === "united states" || country === "united states of america") return true
  if (country === "liberia" || country === "lr" || country === "myanmar" || country === "mm" || country === "burma") return true
  return false
}

function measurementLocale(lcAll, lcMeasurement, fallbackLocale) {
  return String(lcAll || lcMeasurement || fallbackLocale || "").replace(/^\s+|\s+$/g, "")
}

function shouldUseImperial(unitOverride, localeName, countryName) {
  var unit = normalizedUnit(unitOverride)
  if (unit === "imperial") return true
  if (unit === "metric") return false
  var countryPreference = countryUsesImperial(countryName)
  if (countryPreference !== null) return countryPreference
  return localeUsesImperial(localeName)
}

// ---- weather condition glyphs (weather block of the Nerd Font) --------

function iconForOpenMeteoCode(code, night) {
  var c = parseInt(String(code || "0"), 10)
  if (c === 0) return iconForCode(113, night)
  if (c === 1 || c === 2) return iconForCode(116, night)
  if (c === 3) return iconForCode(119, night)
  if (c === 45 || c === 48) return iconForCode(143, night)
  if (c === 51 || c === 53 || c === 55 || c === 56 || c === 57 || c === 61) return iconForCode(266, night)
  if (c === 63 || c === 65 || c === 66 || c === 67 || c === 80 || c === 81 || c === 82) return iconForCode(308, night)
  if (c === 71 || c === 73 || c === 75 || c === 77 || c === 85 || c === 86) return iconForCode(338, night)
  if (c === 95 || c === 96 || c === 99) return iconForCode(389, night)
  return iconForCode(119, night)
}

function iconForCode(code, night) {
  var c = parseInt(String(code || "0"), 10)
  switch (c) {
    case 113: return night ? "\uE32B" : "\uE30D"
    case 116: return night ? "\uE32E" : "\uE302"
    case 119: case 122: return "\uE33D"
    case 143: case 248: case 260: return night ? "\uE346" : "\uE313"
    case 176: case 263: case 353: return night ? "\uE333" : "\uE308"
    case 179: case 227: case 230: case 323: case 326: case 368: return night ? "\uE327" : "\uE30A"
    case 182: case 185: case 281: case 284: case 311: case 314:
    case 317: case 320: case 350: case 362: case 365: case 374: case 377: return "\uE3AD"
    case 200: case 386: case 389: case 392: case 395: return "\uE31D"
    case 266: case 293: case 296: case 299: case 302: case 305: case 308: case 356: case 359: return "\uE318"
    case 329: case 332: case 335: case 338: case 371: return "\uE31A"
    default: return "\uE33D"
  }
}

function clockMinutes(text) {
  var match = String(text || "").match(/^(\d{1,2}):(\d{2})\s*([AaPp][Mm])?$/)
  if (!match) return null
  var hour = parseInt(match[1], 10)
  var minute = parseInt(match[2], 10)
  if (!isFinite(hour) || !isFinite(minute) || hour > 23 || minute > 59) return null
  if (match[3]) {
    var pm = match[3].toLowerCase() === "pm"
    hour = hour % 12 + (pm ? 12 : 0)
  }
  return hour * 60 + minute
}

function isNightAt(time, sunrise, sunset) {
  var rise = clockMinutes(sunrise)
  var set = clockMinutes(sunset)
  if (rise === null || set === null) return false
  var minutes = Math.floor(time / 100) * 60 + (time % 100)
  return minutes < rise || minutes >= set
}

// ---- wttr.in j1 -------------------------------------------------------

function parseWttr(raw, sanitizer) {
  var text = String(raw === undefined || raw === null ? "" : raw)
  if (text === "" || text.length > 250000) return null
  var data
  try { data = JSON.parse(text) } catch (e) { return null }
  if (!data || typeof data !== "object") return null

  var cc = Array.isArray(data.current_condition) && data.current_condition[0] ? data.current_condition[0] : null
  if (!cc) return null

  var area = Array.isArray(data.nearest_area) && data.nearest_area[0] ? data.nearest_area[0] : null
  var latitude = area ? num(area.latitude) : null
  var longitude = area ? num(area.longitude) : null
  if (latitude !== null && Math.abs(latitude) > 90) latitude = null
  if (longitude !== null && Math.abs(longitude) > 180) longitude = null

  var daysRaw = Array.isArray(data.weather) ? data.weather : []
  var todayRaw = daysRaw[0] && typeof daysRaw[0] === "object" ? daysRaw[0] : null
  var astronomy = todayRaw && Array.isArray(todayRaw.astronomy) && todayRaw.astronomy[0] ? todayRaw.astronomy[0] : null
  var sunrise = astronomy ? cleanText(astronomy.sunrise, 12, sanitizer) : ""
  var sunset = astronomy ? cleanText(astronomy.sunset, 12, sanitizer) : ""

  var current = {
    tempC: num(cc.temp_C),
    tempF: num(cc.temp_F),
    feelsC: num(cc.FeelsLikeC),
    feelsF: num(cc.FeelsLikeF),
    code: int(cc.weatherCode, 0),
    condition: cleanText(firstValue(cc.weatherDesc), 64, sanitizer),
    humidity: num(cc.humidity),
    uv: num(cc.uvIndex),
    precipMM: num(cc.precipMM),
    precipIn: num(cc.precipInches),
    pressureHpa: num(cc.pressure),
    pressureIn: num(cc.pressureInches),
    visibilityKm: num(cc.visibility),
    visibilityMi: num(cc.visibilityMiles),
    windKmph: num(cc.windspeedKmph),
    windMiles: num(cc.windspeedMiles),
    windDir: cleanText(cc.winddir16Point, 8, sanitizer),
    cloudcover: num(cc.cloudcover)
  }

  var today = {
    maxC: rounded(todayRaw && todayRaw.maxtempC, 0),
    minC: rounded(todayRaw && todayRaw.mintempC, 0),
    maxF: rounded(todayRaw && todayRaw.maxtempF, 0),
    minF: rounded(todayRaw && todayRaw.mintempF, 0),
    uv: num(todayRaw && todayRaw.uvIndex),
    sunrise: sunrise,
    sunset: sunset,
    moonPhase: astronomy ? cleanText(astronomy.moon_phase, 32, sanitizer) : "",
    moonIllumination: astronomy ? num(astronomy.moon_illumination) : null
  }

  var hourly = []
  if (todayRaw && Array.isArray(todayRaw.hourly)) {
    for (var h = 0; h < todayRaw.hourly.length && hourly.length < 8; h++) {
      var slot = todayRaw.hourly[h]
      if (!slot || typeof slot !== "object") continue
      var time = int(slot.time, 0)
      var slotCode = int(slot.weatherCode, 0)
      hourly.push({
        time: time,
        code: slotCode,
        glyph: iconForCode(slotCode, isNightAt(time, sunrise, sunset)),
        tempC: num(slot.tempC),
        tempF: num(slot.tempF),
        feelsC: num(slot.FeelsLikeC),
        feelsF: num(slot.FeelsLikeF),
        chanceRain: int(slot.chanceofrain, 0),
        chanceSnow: int(slot.chanceofsnow, 0),
        windKmph: num(slot.windspeedKmph),
        precipMM: num(slot.precipMM)
      })
    }
  }

  var days = []
  for (var d = 0; d < daysRaw.length && days.length < 3; d++) {
    var day = daysRaw[d]
    if (!day || typeof day !== "object") continue
    var date = cleanText(day.date, 10, sanitizer)
    if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) continue
    var dayAstro = Array.isArray(day.astronomy) && day.astronomy[0] ? day.astronomy[0] : null
    var dayHours = Array.isArray(day.hourly) ? day.hourly : []
    var noon = null
    var noonDistance = 9999
    var chanceRain = 0
    var windKmph = 0
    var precipMM = 0
    for (var j = 0; j < dayHours.length; j++) {
      var hour = dayHours[j]
      if (!hour || typeof hour !== "object") continue
      var hourTime = int(hour.time, 0)
      var distance = Math.abs(hourTime - 1200)
      if (distance < noonDistance) {
        noonDistance = distance
        noon = hour
      }
      var rainChance = int(hour.chanceofrain, 0)
      if (rainChance > chanceRain) chanceRain = rainChance
      var wind = num(hour.windspeedKmph)
      if (wind !== null && wind > windKmph) windKmph = wind
      var precip = num(hour.precipMM)
      if (precip !== null) precipMM += precip
    }
    var dayCode = noon ? int(noon.weatherCode, 0) : 0
    days.push({
      date: date,
      maxC: rounded(day.maxtempC, 0),
      minC: rounded(day.mintempC, 0),
      maxF: rounded(day.maxtempF, 0),
      minF: rounded(day.mintempF, 0),
      uv: num(day.uvIndex),
      code: dayCode,
      glyph: iconForCode(dayCode, false),
      chanceRain: chanceRain,
      windKmph: rounded(windKmph, 0),
      precipMM: rounded(precipMM, 1),
      sunrise: dayAstro ? cleanText(dayAstro.sunrise, 12, sanitizer) : "",
      sunset: dayAstro ? cleanText(dayAstro.sunset, 12, sanitizer) : ""
    })
  }

  return {
    place: area ? cleanText(firstValue(area.areaName), 64, sanitizer) : "",
    country: area ? cleanText(firstValue(area.country), 48, sanitizer) : "",
    latitude: latitude,
    longitude: longitude,
    updated: cleanText(cc.observation_time, 16, sanitizer),
    current: current,
    today: today,
    hourly: hourly,
    days: days
  }
}

// ---- Open-Meteo daily forecast ----------------------------------------

function parseOpenMeteo(raw, sanitizer) {
  var text = String(raw === undefined || raw === null ? "" : raw)
  if (text === "" || text.length > 200000) return null
  var data
  try { data = JSON.parse(text) } catch (e) { return null }
  if (!data || typeof data !== "object") return null
  var daily = data.daily
  if (!daily || !Array.isArray(daily.time)) return null

  var days = []
  for (var i = 0; i < daily.time.length && days.length < 5; i++) {
    var date = cleanText(daily.time[i], 10, sanitizer)
    if (!/^\d{4}-\d{2}-\d{2}$/.test(date)) continue
    var code = daily.weather_code ? int(daily.weather_code[i], 0) : 0
    var maxC = num(daily.temperature_2m_max ? daily.temperature_2m_max[i] : null)
    var minC = num(daily.temperature_2m_min ? daily.temperature_2m_min[i] : null)
    var sunrise = daily.sunrise && daily.sunrise[i] ? cleanText(String(daily.sunrise[i]).slice(11, 16), 8, sanitizer) : ""
    var sunset = daily.sunset && daily.sunset[i] ? cleanText(String(daily.sunset[i]).slice(11, 16), 8, sanitizer) : ""
    days.push({
      date: date,
      maxC: rounded(maxC, 0),
      minC: rounded(minC, 0),
      maxF: rounded(celsiusToFahrenheit(maxC), 0),
      minF: rounded(celsiusToFahrenheit(minC), 0),
      uv: rounded(daily.uv_index_max ? daily.uv_index_max[i] : null, 1),
      code: code,
      glyph: iconForOpenMeteoCode(code, false),
      chanceRain: int(daily.precipitation_probability_max ? daily.precipitation_probability_max[i] : 0, 0),
      windKmph: rounded(daily.wind_speed_10m_max ? daily.wind_speed_10m_max[i] : null, 0),
      precipMM: rounded(daily.precipitation_sum ? daily.precipitation_sum[i] : null, 1),
      sunrise: sunrise,
      sunset: sunset
    })
  }
  return days.length > 0 ? { days: days } : null
}
