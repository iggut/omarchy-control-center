import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import vm from "node:vm"

const source = readFileSync(new URL("./Stats.js", import.meta.url), "utf8")
  .replace(/^\.pragma library\s*/, "")
const context = {}
vm.createContext(context)
vm.runInContext(source, context)

assert.equal(context.clamp(5, 0, 10), 5)
assert.equal(context.clamp(-1, 0, 10), 0)
assert.equal(context.clamp("nope", 2, 10), 2)

const mem = context.parseMeminfo([
  "MemTotal:       16384000 kB",
  "MemFree:         2048000 kB",
  "MemAvailable:    8192000 kB",
  "Buffers:          512000 kB",
  "SwapTotal:       4096000 kB"
].join("\n"))
assert.equal(mem.totalBytes, 16384000 * 1024)
assert.equal(mem.availableBytes, 8192000 * 1024)
assert.equal(mem.usedBytes, (16384000 - 8192000) * 1024)
assert.equal(mem.percent, 50)
assert.equal(context.parseMeminfo("").percent, 0)

// Without MemAvailable the free figure stands in.
const oldMem = context.parseMeminfo("MemTotal: 1000 kB\nMemFree: 250 kB")
assert.equal(oldMem.percent, 75)

const first = context.parseCpuSample("cpu  10 0 10 50 0 0 0 0 0 0\ncpu0 1 2 3 4")
const second = context.parseCpuSample("cpu  60 0 40 70 0 0 0 0 0 0")
assert.equal(first.total, 70)
assert.equal(first.idle, 50)
assert.equal(second.total, 170)
assert.equal(context.cpuPercent(first, second), 80)
assert.equal(context.cpuPercent(null, second), -1)
assert.equal(context.cpuPercent(second, second), -1)
assert.equal(context.parseCpuSample("nothing"), null)

assert.equal(context.parseUptime("90061.42 12345.00"), 90061.42)
assert.equal(context.parseUptime(""), 0)
assert.equal(context.parseLoadavg("0.42 0.31 0.20 2/900 12345"), 0.42)
assert.equal(context.parseLoadavg("garbage"), 0)

const net = context.parseNetDev([
  "Inter-|   Receive                                                |  Transmit",
  " face |bytes    packets errs drop fifo frame compressed multicast|bytes    packets errs drop fifo colls carrier compressed",
  "    lo: 100 1 0 0 0 0 0 0 100 1 0 0 0 0 0 0",
  "enp7s0: 1000 10 0 0 0 0 0 0 400 4 0 0 0 0 0 0",
  "  wlo1: 2500 20 0 0 0 0 0 0 600 6 0 0 0 0 0 0"
].join("\n"))
assert.equal(net.rxBytes, 3500)
assert.equal(net.txBytes, 1000)
assert.equal(context.parseNetDev("").rxBytes, 0)

const rates = context.netRates({ rxBytes: 1000, txBytes: 500 }, { rxBytes: 3000, txBytes: 1500 }, 2)
assert.equal(rates.rx, 1000)
assert.equal(rates.tx, 500)
assert.equal(context.netRates({ rxBytes: 3000, txBytes: 0 }, { rxBytes: 10, txBytes: 0 }, 2).rx, 0)
assert.equal(context.netRates(null, { rxBytes: 1, txBytes: 1 }, 2).rx, 0)
assert.equal(context.netRates({ rxBytes: 0, txBytes: 0 }, { rxBytes: 10, txBytes: 10 }, 0).rx, 0)

const shellValues = context.parseKeyValues([
  "percentage\t87%",
  "state\tdischarging",
  "rate\t13.1W",
  "health\t94%",
  "cycles\t203",
  "limit_supported\t1",
  "limit_state\ton",
  "limit_end\t80",
  "bad key\tignored",
  "noTabHere"
].join("\n"))
assert.equal(shellValues.percentage, "87%")
assert.equal(shellValues.rate, "13.1W")
assert.equal(shellValues.health, "94%")
assert.equal(shellValues.limit_supported, "1")
assert.equal(shellValues.limit_end, "80")
assert.equal(shellValues["bad key"], undefined)
assert.equal(Object.keys(context.parseKeyValues("")).length, 0)

assert.equal(context.formatUptime(90061), "1d 1h")
assert.equal(context.formatUptime(3725), "1h 2m")
assert.equal(context.formatUptime(125), "2m")
assert.equal(context.formatUptime(0), "0m")
assert.equal(context.formatBytes(0), "0 B")
assert.equal(context.formatBytes(1536), "1.5 KB")
assert.equal(context.formatBytes(1024 * 1024 * 1024 * 5), "5.0 GB")

const release = context.parseOsRelease('NAME="Omarchy"\nPRETTY_NAME="Omarchy Linux"\nID=omarchy')
assert.equal(release, "Omarchy Linux")
assert.equal(context.parseOsRelease("NAME=Foo"), "Foo")
assert.equal(context.parseOsRelease(""), "")

assert.equal(context.parseCpuModel("processor : 0\nmodel name : AMD Ryzen 9 7950X 16-Core Processor\n"), "AMD Ryzen 9 7950X 16-Core Processor")
assert.equal(context.parseCpuModel(""), "")

console.log("stats.test.mjs ok")
