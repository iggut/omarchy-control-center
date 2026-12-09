import QtQuick
import qs.Commons
import qs.Commons as Commons

// Quiet placeholder for a tab or card with nothing to show yet.
Column {
  id: root

  property color foreground: Commons.Color.popups.text
  property string glyph: ""
  property string title: ""
  property string detail: ""

  spacing: Style.space(6)
  topPadding: Style.space(10)
  bottomPadding: Style.space(10)

  Text {
    anchors.horizontalCenter: parent.horizontalCenter
    textFormat: Text.PlainText
    text: root.glyph
    color: Util.alpha(root.foreground, 0.35)
    font.family: Style.font.family
    font.pixelSize: Style.font.displayLarge
  }

  Text {
    anchors.horizontalCenter: parent.horizontalCenter
    textFormat: Text.PlainText
    text: root.title
    color: Util.alpha(root.foreground, 0.8)
    font.family: Style.font.family
    font.pixelSize: Style.font.subtitle
    font.bold: true
  }

  Text {
    anchors.horizontalCenter: parent.horizontalCenter
    width: parent.width
    horizontalAlignment: Text.AlignHCenter
    wrapMode: Text.WordWrap
    textFormat: Text.PlainText
    visible: root.detail !== ""
    text: root.detail
    color: Util.alpha(root.foreground, 0.55)
    font.family: Style.font.family
    font.pixelSize: Style.font.caption
  }
}
