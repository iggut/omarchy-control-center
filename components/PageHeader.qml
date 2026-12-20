import QtQuick
import qs.Commons
import qs.Commons as Commons

// Page title block: an accent tile with the page glyph, a bold heading, a
// quiet detail line, and an optional control pinned to the trailing edge.
Item {
  id: root

  property string glyph: ""
  property string title: ""
  property string detail: ""
  property color foreground: Commons.Color.popups.text
  property Component trailing: null

  implicitWidth: parent ? parent.width : 0
  implicitHeight: Math.max(iconBox.height, labels.implicitHeight, trailingLoader.height)

  Rectangle {
    id: iconBox
    width: Style.space(42)
    height: width
    radius: Math.max(8, Style.cornerRadius - 2)
    color: Util.alpha(Commons.Color.accent, 0.16)
    border.width: Math.max(1, Style.space(1))
    border.color: Util.alpha(Commons.Color.accent, 0.28)
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter

    Text {
      anchors.centerIn: parent
      textFormat: Text.PlainText
      text: root.glyph
      color: Commons.Color.accent
      font.family: Style.font.family
      font.pixelSize: Math.round(iconBox.width * 0.48)
    }
  }

  Column {
    id: labels
    anchors.left: iconBox.right
    anchors.leftMargin: Style.space(12)
    anchors.right: trailingLoader.left
    anchors.rightMargin: Style.space(10)
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space(2)

    Text {
      textFormat: Text.PlainText
      width: parent.width
      text: root.title
      color: root.foreground
      font.family: Style.font.family
      font.pixelSize: Style.font.heading
      font.bold: true
      elide: Text.ElideRight
    }

    Text {
      textFormat: Text.PlainText
      width: parent.width
      visible: root.detail !== ""
      text: root.detail
      color: Util.alpha(root.foreground, 0.58)
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
      elide: Text.ElideRight
    }
  }

  Loader {
    id: trailingLoader
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    sourceComponent: root.trailing
  }
}
