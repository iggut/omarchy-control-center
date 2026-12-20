import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Labeled switch card: tonal icon tile, title and optional description on
// the left, the shell's own ToggleSwitch on the right. Clicking anywhere on
// the row emits `clicked()`; the caller flips `checked`.
BorderSurface {
  id: root

  property string glyph: ""
  property string label: ""
  property string description: ""
  property bool checked: false
  property color foreground: Commons.Color.popups.text
  property color accent: Commons.Color.accent
  property string fontFamily: Style.font.family
  property real titleSize: Style.font.body
  property real descriptionSize: Style.font.caption
  signal clicked()

  readonly property bool hot: mouse.containsMouse
  readonly property color accentColor: accent
  readonly property bool rounded: Style.cornerRadius > 0

  activeFocusOnTab: true
  Keys.onReturnPressed: root.clicked()
  Keys.onEnterPressed: root.clicked()
  Keys.onSpacePressed: root.clicked()

  implicitWidth: Style.space(240)
  implicitHeight: Math.max(content.implicitHeight + Style.space(14), Style.space(48))
  radius: Style.cornerRadius
  color: checked ? Util.alpha(accentColor, 0.12)
    : hot ? Util.alpha(foreground, 0.09)
    : Util.alpha(foreground, 0.055)
  borderSpec: Border.flat(checked || activeFocus ? Util.alpha(accentColor, 0.32)
    : hot ? Util.alpha(foreground, 0.14)
    : Util.alpha(foreground, 0.075), Math.max(1, Style.space(1)))
  opacity: enabled ? 1 : 0.5

  Behavior on color { ColorAnimation { duration: Style.duration(120) } }

  Row {
    id: content
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    anchors.leftMargin: Style.space(10)
    anchors.rightMargin: Style.space(10)
    spacing: Style.space(10)

    Rectangle {
      id: glyphBox
      visible: root.glyph !== ""
      width: visible ? Style.space(28) : 0
      height: width
      anchors.verticalCenter: parent.verticalCenter
      radius: Math.max(6, Style.cornerRadius - 6)
      color: root.checked ? Util.alpha(root.accentColor, 0.20) : Util.alpha(root.foreground, 0.065)
      border.width: Math.max(1, Style.space(1))
      border.color: root.checked ? Util.alpha(root.accentColor, 0.30) : Util.alpha(root.foreground, 0.05)

      Text {
        anchors.centerIn: parent
        textFormat: Text.PlainText
        text: root.glyph
        color: root.checked ? root.accentColor : root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.title
      }
    }

    Column {
      width: Math.max(0, parent.width - (glyphBox.visible ? glyphBox.width + parent.spacing : 0)
        - track.width - parent.spacing)
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(1)

      Text {
        textFormat: Text.PlainText
        width: parent.width
        text: root.label
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: root.titleSize
        font.bold: true
        elide: Text.ElideRight
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        visible: root.description !== ""
        text: root.description
        color: Util.alpha(root.foreground, 0.58)
        font.family: root.fontFamily
        font.pixelSize: root.descriptionSize
        elide: Text.ElideRight
      }
    }

    ToggleSwitch {
      id: track
      checked: root.checked
      rounded: root.rounded
      foreground: root.foreground
      accent: root.accentColor
      interactive: false
      anchors.verticalCenter: parent.verticalCenter
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    onClicked: root.clicked()
  }
}
