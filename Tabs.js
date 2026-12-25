.pragma library

// Tab order helpers for the sidebar. The stored order names visible tabs; a
// tab added by a later version, or one returning from hiddenTabs, is appended
// in its default position instead of being dropped.

function normalizeOrder(preferred, allowed) {
  var allowedList = Array.isArray(allowed) ? allowed : []
  var source = Array.isArray(preferred) ? preferred : []
  var seen = {}
  var out = []
  for (var i = 0; i < source.length && out.length < 64; i++) {
    var id = String(source[i])
    if (allowedList.indexOf(id) === -1 || seen[id]) continue
    seen[id] = true
    out.push(id)
  }
  for (var j = 0; j < allowedList.length && out.length < 64; j++) {
    var fallback = String(allowedList[j])
    if (seen[fallback]) continue
    seen[fallback] = true
    out.push(fallback)
  }
  return out
}

function moveId(list, from, to) {
  var items = Array.isArray(list) ? list.slice() : []
  if (from < 0 || from >= items.length || to < 0 || to >= items.length || from === to) return items
  var moved = items.splice(from, 1)[0]
  items.splice(to, 0, moved)
  return items
}

function parseOrder(raw) {
  var text = String(raw || "").trim()
  if (text === "" || text.length > 2000) return []
  var data
  try { data = JSON.parse(text) } catch (e) { return [] }
  if (!Array.isArray(data)) return []
  var out = []
  for (var i = 0; i < data.length && out.length < 32; i++) {
    if (typeof data[i] !== "string") continue
    var id = data[i]
    if (id === "" || id.length > 32 || out.indexOf(id) !== -1) continue
    out.push(id)
  }
  return out
}

// Unlike the sidebar, shortcuts only include explicit picks. A saved empty
// array means to follow the widget configuration again.
function shortcuts(source, allowed) {
  if (!Array.isArray(source)) return []
  var out = []
  for (var i = 0; i < source.length && out.length < 12; i++) {
    var id = source[i] === "wallpaper" ? "appearance" : source[i]
    if (typeof id === "string" && allowed.indexOf(id) !== -1 && out.indexOf(id) === -1) out.push(id)
  }
  return out
}
