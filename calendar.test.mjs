import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import vm from "node:vm"

const source = readFileSync(new URL("./Calendar.js", import.meta.url), "utf8")
  .replace(/^\.pragma library\s*/, "")
const context = {}
vm.createContext(context)
vm.runInContext(source, context)

// Values cross the vm realm as its own Array/Object prototypes, which
// deepStrictEqual rejects; compare their plain JSON shape instead.
const plain = (value) => JSON.parse(JSON.stringify(value))

assert.equal(context.pad2(4), "04")
assert.equal(context.dateKey(2026, 11, 8), "2026-12-08")
assert.equal(context.keyForDate(new Date(2026, 11, 8)), "2026-12-08")
assert.equal(context.daysInMonth(2024, 1), 29)
assert.deepEqual(plain(context.weekdayOrder(0)), [0, 1, 2, 3, 4, 5, 6])
assert.deepEqual(plain(context.weekdayOrder(1)), [1, 2, 3, 4, 5, 6, 0])
assert.deepEqual(plain(context.stepMonth(2026, 11, 1)), { year: 2027, month: 0 })
assert.deepEqual(plain(context.stepMonth(2026, 0, -1)), { year: 2025, month: 11 })
assert.deepEqual(plain(context.stepMonth(2026, 0, 13)), { year: 2027, month: 1 })

assert.equal(context.isoWeek(2026, 11, 8), 50)
assert.equal(context.isoWeek(2026, 0, 1), 1)
assert.equal(context.isoWeek(2021, 0, 1), 53)
assert.equal(context.isoWeek(2024, 11, 30), 1)

const weeks = context.monthGrid(2026, 11, 0, "2026-12-08")
assert.equal(weeks.length, 6)
for (const week of weeks) assert.equal(week.days.length, 7)
assert.equal(weeks[0].days[0].key, "2026-11-29")
assert.equal(weeks[5].days[6].key, "2027-01-09")
assert.equal(weeks[0].week, 49)
assert.equal(weeks[5].week, 1)
for (let i = 1; i < weeks.length; i++) {
  const step = weeks[i].week - weeks[i - 1].week
  assert.ok(step === 1 || (step < 0 && weeks[i].week === 1), "weeks advance or roll over at the new year")
}

const flat = weeks.flatMap((week) => week.days)
assert.equal(flat.filter((cell) => cell.inMonth).length, 31)
const today = flat.filter((cell) => cell.today)
assert.equal(today.length, 1)
assert.equal(today[0].key, "2026-12-08")
assert.equal(today[0].inMonth, true)

// A leap February still fills six weeks and marks 29 days.
const leap = context.monthGrid(2024, 1, 1, "2024-02-29").flatMap((week) => week.days)
assert.equal(leap.filter((cell) => cell.inMonth).length, 29)

// todayKey outside the shown month marks nothing.
const other = context.monthGrid(2026, 11, 0, "2020-01-01").flatMap((week) => week.days)
assert.equal(other.filter((cell) => cell.today).length, 0)

console.log("calendar.test.mjs ok")
