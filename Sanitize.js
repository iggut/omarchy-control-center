.pragma library

// Display strings from players, networks, files, and commands are untrusted.
// Strip the characters QML rich text would act on, then cap the length.
function plain(value, limit) {
  var max = limit === undefined || limit === null ? 160 : Number(limit)
  if (!isFinite(max) || max < 0) max = 0
  if (max > 400) max = 400

  var text = String(value === undefined || value === null ? "" : value)
  text = text.replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/g, "")
  text = text.replace(/[<>&]/g, "")
  text = text.replace(/\s+/g, " ").replace(/^\s+|\s+$/g, "")
  if (text.length > max) text = text.slice(0, max)
  return text
}
