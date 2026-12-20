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

  Rectangle {
    anchors.horizontalCenter: parent.horizontalCenter
    width: Style.space(54)
    height: width
    radius: width / 2
    color: Util.alpha(Commons.Color.accent, 0.12)
    border.width: Math.max(1, Style.space(1))
    border.color: Util.alpha(Commons.Color.accent, 0.22)

    Text {
      anchors.centerIn: parent
      textFormat: Text.PlainText
      text: root.glyph
      color: Commons.Color.accent
      font.family: Style.font.family
      font.pixelSize: Style.font.display
    }
  }

  Text {
    anchors.horizontalCenter: parent.horizontalCenter
    textFormat: Text.PlainText
    text: root.title
    color: Util.alpha(root.foreground, 0.9)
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
