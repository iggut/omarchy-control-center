.pragma library

// Pure parsers for /proc and small display formatters. No Qt, so the same
// functions run under node in stats.test.mjs and inside the panel.

function clamp(value, min, max) {
  var n = Number(value)
  if (!isFinite(n)) n = min
  return Math.max(min, Math.min(max, n))
}

function parseMeminfo(text) {
  var total = 0
  var available = 0
  var free = 0
  var lines = String(text || "").split("\n")
  for (var i = 0; i < lines.length; i++) {
    var match = lines[i].match(/^([A-Za-z_()]+):\s+(\d+)/)
    if (!match) continue
    var bytes = Number(match[2]) * 1024
    if (match[1] === "MemTotal") total = bytes
    else if (match[1] === "MemAvailable") available = bytes
    else if (match[1] === "MemFree") free = bytes
  }
  if (available <= 0) available = free
  if (total <= 0) return { totalBytes: 0, availableBytes: 0, usedBytes: 0, percent: 0 }
  available = clamp(available, 0, total)
  var used = total - available
  return {
    totalBytes: total,
    availableBytes: available,
    usedBytes: used,
    percent: Math.round(used / total * 100)
  }
}

// { total, idle } from the aggregate "cpu" line, or null.
function parseCpuSample(text) {
  var lines = String(text || "").split("\n")
  for (var i = 0; i < lines.length; i++) {
    if (!/^cpu\s/.test(lines[i])) continue
    var fields = lines[i].replace(/\s+$/, "").split(/\s+/).slice(1)
    var total = 0
    var parts = []
    for (var f = 0; f < fields.length; f++) {
      var n = Number(fields[f])
      if (!isFinite(n) || n < 0) n = 0
      parts.push(n)
      total += n
    }
    var idle = (parts[3] || 0) + (parts[4] || 0)
    return { total: total, idle: idle }
  }
  return null
}

// Busy share between two samples, -1 until there are two.
function cpuPercent(previous, next) {
  if (!previous || !next) return -1
  var totalDelta = next.total - previous.total
  var idleDelta = next.idle - previous.idle
  if (!(totalDelta > 0)) return -1
  return Math.round(clamp((1 - idleDelta / totalDelta) * 100, 0, 100))
}

function parseUptime(text) {
  var first = String(text || "").trim().split(/\s+/)[0]
  var n = Number(first)
  return isFinite(n) && n >= 0 ? n : 0
}

function parseLoadavg(text) {
  var first = String(text || "").trim().split(/\s+/)[0]
  var n = Number(first)
  return isFinite(n) && n >= 0 ? n : 0
}

// Totals across every non-loopback interface in /proc/net/dev.
function parseNetDev(text) {
  var rx = 0
  var tx = 0
  var lines = String(text || "").split("\n")
  for (var i = 2; i < lines.length; i++) {
    var line = lines[i]
    var colon = line.indexOf(":")
    if (colon < 0) continue
    var iface = line.slice(0, colon).replace(/\s+/g, "")
    if (iface === "" || iface === "lo") continue
    var fields = line.slice(colon + 1).replace(/^\s+/, "").split(/\s+/)
    var received = Number(fields[0])
    var sent = Number(fields[8])
    if (isFinite(received) && received > 0) rx += received
    if (isFinite(sent) && sent > 0) tx += sent
  }
  return { rxBytes: rx, txBytes: tx }
}

// Bytes per second between two counter samples. Counters reset on interface
// changes, so a drop reads as no traffic rather than a huge negative rate.
function netRates(previous, next, seconds) {
  var span = Number(seconds)
  if (!previous || !next || !isFinite(span) || span <= 0) return { rx: 0, tx: 0 }
  return {
    rx: Math.max(0, (Number(next.rxBytes) - Number(previous.rxBytes)) / span),
    tx: Math.max(0, (Number(next.txBytes) - Number(previous.txBytes)) / span)
  }
}

function parseKeyValues(text) {
  var out = {}
  var lines = String(text || "").split("\n")
  for (var i = 0; i < lines.length && i < 200; i++) {
    var line = lines[i]
    var tab = line.indexOf("\t")
    if (tab <= 0) continue
    var key = line.slice(0, tab).trim()
    if (!/^[a-z][a-z0-9_]{0,30}$/.test(key)) continue
    var value = line.slice(tab + 1).trim()
    if (value.length > 120) value = value.slice(0, 120)
    out[key] = value
  }
  return out
}

function formatUptime(seconds) {
  var s = Math.max(0, Math.floor(Number(seconds) || 0))
  var days = Math.floor(s / 86400)
  s -= days * 86400
  var hours = Math.floor(s / 3600)
  s -= hours * 3600
  var minutes = Math.floor(s / 60)
  if (days > 0) return days + "d " + hours + "h"
  if (hours > 0) return hours + "h " + minutes + "m"
  return minutes + "m"
}

function formatBytes(bytes) {
  var b = Math.max(0, Number(bytes) || 0)
  var units = ["B", "KB", "MB", "GB", "TB"]
  var index = 0
  while (b >= 1024 && index < units.length - 1) {
    b /= 1024
    index++
  }
  var shown = index === 0 ? Math.round(b) : b.toFixed(b >= 100 ? 0 : 1)
  return shown + " " + units[index]
}

function parseOsRelease(text) {
  var values = {}
  var lines = String(text || "").split("\n")
  for (var i = 0; i < lines.length; i++) {
    var eq = lines[i].indexOf("=")
    if (eq <= 0) continue
    var key = lines[i].slice(0, eq).trim()
    var value = lines[i].slice(eq + 1).trim()
    if (value.length >= 2 && value.charAt(0) === '"' && value.charAt(value.length - 1) === '"')
      value = value.slice(1, -1)
    values[key] = value
  }
  return values.PRETTY_NAME || values.NAME || ""
}

function parseCpuModel(text) {
  var lines = String(text || "").split("\n")
  for (var i = 0; i < lines.length; i++) {
    var match = lines[i].match(/^model name\s*:\s*(.+)$/)
    if (match) return match[1].replace(/\s+/g, " ").trim()
  }
  return ""
}

if (typeof module !== "undefined") {
  module.exports = {
    clamp: clamp,
    parseMeminfo: parseMeminfo,
    parseCpuSample: parseCpuSample,
    cpuPercent: cpuPercent,
    parseUptime: parseUptime,
    parseLoadavg: parseLoadavg,
    parseNetDev: parseNetDev,
    netRates: netRates,
    parseKeyValues: parseKeyValues,
    formatUptime: formatUptime,
    formatBytes: formatBytes,
    parseOsRelease: parseOsRelease,
    parseCpuModel: parseCpuModel
  }
}
