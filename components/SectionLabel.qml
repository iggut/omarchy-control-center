import QtQuick
import qs.Commons
import qs.Commons as Commons

// Small tracked heading above a group of rows or cards.
Text {
  id: root

  property color foreground: Commons.Color.popups.text

  textFormat: Text.PlainText
  color: Util.alpha(foreground, 0.52)
  font.family: Style.font.family
  font.pixelSize: Style.font.caption
  font.bold: true
  font.letterSpacing: 1.0
}
