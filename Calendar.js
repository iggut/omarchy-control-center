.pragma library

// Calendar math for the control center's month grid. Locale-free: QML owns
// month and weekday names through Qt.locale, this file only moves dates.

function pad2(value) {
  var n = Number(value)
  return (n < 10 ? "0" : "") + n
}

function dateKey(year, month, day) {
  return Number(year) + "-" + pad2(Number(month) + 1) + "-" + pad2(day)
}

function keyForDate(date) {
  return dateKey(date.getFullYear(), date.getMonth(), date.getDate())
}

function daysInMonth(year, month) {
  return new Date(Number(year), Number(month) + 1, 0).getDate()
}

function firstWeekday(year, month) {
  return new Date(Number(year), Number(month), 1).getDay()
}

function normalizeWeekStart(value) {
  var n = Number(value)
  if (!isFinite(n)) return 0
  return ((Math.round(n) % 7) + 7) % 7
}

// Weekday indices in display order, starting at `weekStart` (0 = Sunday,
// matching both Date.getDay() and Qt's Locale.Sunday).
function weekdayOrder(weekStart) {
  var start = normalizeWeekStart(weekStart)
  var out = []
  for (var i = 0; i < 7; i++) out.push((start + i) % 7)
  return out
}

function stepMonth(year, month, delta) {
  var date = new Date(Number(year), Number(month) + Number(delta), 1)
  return { year: date.getFullYear(), month: date.getMonth() }
}

// ISO 8601 week number: the week counting from the first Thursday.
function isoWeek(year, month, day) {
  var date = new Date(Date.UTC(Number(year), Number(month), Number(day)))
  var dayNum = (date.getUTCDay() + 6) % 7
  date.setUTCDate(date.getUTCDate() - dayNum + 3)
  var firstThursday = new Date(Date.UTC(date.getUTCFullYear(), 0, 4))
  var firstDayNum = (firstThursday.getUTCDay() + 6) % 7
  firstThursday.setUTCDate(firstThursday.getUTCDate() - firstDayNum + 3)
  return 1 + Math.round((date.getTime() - firstThursday.getTime()) / 604800000)
}

// Six weeks of cells, each { day, key, inMonth, today }, grouped with their
// ISO week number. Six rows always, so the grid does not jump height as the
// user steps through months.
function monthGrid(year, month, weekStart, todayKey) {
  var y = Number(year)
  var m = Number(month)
  var start = normalizeWeekStart(weekStart)
  var lead = (firstWeekday(y, m) - start + 7) % 7
  var total = daysInMonth(y, m)
  var prevMonth = m === 0 ? 11 : m - 1
  var prevYear = m === 0 ? y - 1 : y
  var prevTotal = daysInMonth(prevYear, prevMonth)
  var cells = []

  for (var i = lead - 1; i >= 0; i--) {
    var prevDay = prevTotal - i
    var prevKey = dateKey(prevYear, prevMonth, prevDay)
    cells.push({ day: prevDay, key: prevKey, inMonth: false, today: prevKey === todayKey })
  }

  for (var day = 1; day <= total; day++) {
    var key = dateKey(y, m, day)
    cells.push({ day: day, key: key, inMonth: true, today: key === todayKey })
  }

  var nextMonth = m === 11 ? 0 : m + 1
  var nextYear = m === 11 ? y + 1 : y
  var nextDay = 1
  while (cells.length < 42) {
    var nextKey = dateKey(nextYear, nextMonth, nextDay)
    cells.push({ day: nextDay, key: nextKey, inMonth: false, today: nextKey === todayKey })
    nextDay++
  }

  var weeks = []
  for (var w = 0; w < 6; w++) {
    var days = cells.slice(w * 7, w * 7 + 7)
    var middle = days[3]
    var parts = middle.key.split("-")
    weeks.push({
      week: isoWeek(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2])),
      days: days
    })
  }
  return weeks
}

if (typeof module !== "undefined") {
  module.exports = {
    pad2: pad2,
    dateKey: dateKey,
    keyForDate: keyForDate,
    daysInMonth: daysInMonth,
    firstWeekday: firstWeekday,
    weekdayOrder: weekdayOrder,
    stepMonth: stepMonth,
    isoWeek: isoWeek,
    monthGrid: monthGrid
  }
}
