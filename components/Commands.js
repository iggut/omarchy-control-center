.pragma library

// Search labels and aliases locally. A number is only accepted as the last
// word of a level command. Never silently clamp a typo into a loud volume.
function normalize(text) {
  return String(text).toLowerCase().replace(/[-‐‑]/g, "").trim().replace(/\s+/g, " ")
}

function search(entries, text) {
  var raw = String(text).trim()
  var match = /^([^\d%+]+?)\s+(\d{1,3})%?$/.exec(raw)
  var value = match ? Number(match[2]) : null
  if (/[\d%]/.test(raw) && (!match || /-\s*\d/.test(raw) || value > 100)) return []
  var query = normalize(match ? match[1] : raw)
  var terms = query.split(" ")
  var results = []
  for (var i = 0; i < entries.length; i++) {
    var item = entries[i]
    if (value !== null && (item.minimum === undefined || value < item.minimum || !query)) continue
    if (value === null && item.minimum !== undefined) continue
    var name = normalize(item.title)
    var words = name + " " + normalize(item.aliases || "")
    if (!terms.every(function(term) { return words.indexOf(term) !== -1 })) continue
    var score = !query || name === query ? 0 : name.indexOf(query) === 0 ? 1
      : name.indexOf(query) !== -1 ? 2 : words.indexOf(" " + query) !== -1 ? 3 : 4
    results.push({ item: item, value: value, score: score, order: i })
  }
  return results.sort(function(a, b) { return a.score - b.score || a.order - b.order })
}
