import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../Glyphs.js" as Glyphs

// One selectable row: glyph, title, optional subtitle, optional trailing
// value or glyph. Hover lifts it, `active` marks the current item and
// `selected` is the keyboard cursor.
BorderSurface {
  id: root

  property color foreground: Commons.Color.popups.text
  property string glyph: ""
  property string title: ""
  property string subtitle: ""
  property string trailing: ""
  property string trailingGlyph: ""
  property bool active: false
  property bool selected: false
  property bool dimmed: false
  property bool showChevron: false
  signal clicked()
  signal rightClicked()

  implicitHeight: Math.max(contentRow.implicitHeight + Style.spacing.xl, Style.space(38))
  radius: Style.cornerRadius
  color: active ? Style.selectedFillFor(foreground, Commons.Color.accent)
    : (mouse.containsMouse || selected) ? Style.hoverFillFor(foreground, Commons.Color.accent)
    : "transparent"
  borderSpec: active || selected
    ? Border.controlSpec("selected", foreground, Commons.Color.accent)
    : Border.none()
  opacity: dimmed ? 0.55 : 1

  Behavior on color { ColorAnimation { duration: Style.duration(100) } }

  Row {
    id: contentRow
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    anchors.leftMargin: Style.space(8)
    anchors.rightMargin: Style.space(8)
    spacing: Style.space(8)

    Text {
      id: glyphText
      textFormat: Text.PlainText
      visible: root.glyph !== ""
      width: visible ? Style.space(22) : 0
      text: root.glyph
      color: root.active ? Commons.Color.accent : root.foreground
      font.family: Style.font.family
      font.pixelSize: Style.font.title
      horizontalAlignment: Text.AlignHCenter
      anchors.verticalCenter: parent.verticalCenter
    }

    Column {
      width: Math.max(0, contentRow.width - glyphText.width - trailingRow.width
        - contentRow.spacing * (trailingRow.width > 0 ? 2 : 1) - Style.space(4))
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(1)

      Text {
        textFormat: Text.PlainText
        width: parent.width
        text: root.title
        color: root.foreground
        font.family: Style.font.family
        font.pixelSize: Style.font.body
        font.bold: root.active
        elide: Text.ElideRight
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        visible: root.subtitle !== ""
        text: root.subtitle
        color: Util.alpha(root.foreground, 0.6)
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        elide: Text.ElideRight
      }
    }

    Row {
      id: trailingRow
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(4)

      Text {
        textFormat: Text.PlainText
        visible: root.trailing !== ""
        text: root.trailing
        color: Util.alpha(root.foreground, 0.7)
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        anchors.verticalCenter: parent.verticalCenter
      }

      Text {
        textFormat: Text.PlainText
        visible: root.trailingGlyph !== ""
        text: root.trailingGlyph
        color: Util.alpha(root.foreground, 0.7)
        font.family: Style.font.family
        font.pixelSize: Style.font.icon
        anchors.verticalCenter: parent.verticalCenter
      }

      Text {
        textFormat: Text.PlainText
        visible: root.showChevron
        text: Glyphs.chevronRight
        color: Util.alpha(root.foreground, 0.4)
        font.family: Style.font.family
        font.pixelSize: Style.font.bodySmall
        anchors.verticalCenter: parent.verticalCenter
      }
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor
    onClicked: function(button) {
      if (button.button === Qt.RightButton) root.rightClicked()
      else root.clicked()
    }
  }
}
