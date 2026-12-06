import QtQuick
import qs.Commons
import qs.Commons as Commons

// Plugin-owned text. PlainText so player names, network names, and command
// output cannot be read as rich text.
Text {
  textFormat: Text.PlainText
  color: Commons.Color.popups.text
  font.family: Style.font.family
  font.pixelSize: Style.font.body
  elide: Text.ElideRight
  wrapMode: Text.NoWrap
}
