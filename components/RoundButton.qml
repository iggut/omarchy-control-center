import QtQuick
import QtQuick.Controls
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Circular icon button: tonal at rest, accent-tinted when active, or solid
// accent when `filled`. Accepts left and right clicks and carries the shell
// tooltip palette.
Rectangle {
  id: root

  property string glyph: ""
  property color foreground: Commons.Color.popups.text
  property color accent: Commons.Color.accent
  property color glyphColor: foreground
  property bool filled: false
  property bool quiet: false
  property bool active: false
  property int size: Style.space(30)
  property string tooltipText: ""
  signal clicked()
  signal rightClicked()

  readonly property bool hot: mouse.containsMouse && enabled

  implicitWidth: size
  implicitHeight: size
  width: size
  height: size
  radius: width / 2
  color: filled ? (hot ? Qt.lighter(accent, 1.08) : accent)
    : quiet ? (hot ? Util.alpha(foreground, 0.12) : "transparent")
    : active ? (hot ? Util.alpha(accent, 0.26) : Util.alpha(accent, 0.18))
    : hot ? Util.alpha(foreground, 0.12)
    : Util.alpha(foreground, 0.06)
  border.width: filled || quiet ? 0 : Math.max(1, Style.space(1))
  border.color: active ? Util.alpha(accent, 0.30) : Util.alpha(foreground, 0.06)
  opacity: enabled ? 1 : 0.4

  Behavior on color { ColorAnimation { duration: Style.duration(120) } }

  Text {
    anchors.centerIn: parent
    textFormat: Text.PlainText
    text: root.glyph
    color: root.filled ? root.glyphColor : (root.active ? root.accent : root.foreground)
    font.family: Style.font.family
    font.pixelSize: Math.max(1, Math.round(root.size * 0.5))
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: function(button) {
      if (button.button === Qt.RightButton) root.rightClicked()
      else root.clicked()
    }
  }

  ToolTip {
    visible: root.tooltipText !== "" && mouse.containsMouse
    text: root.tooltipText
    delay: 400
    padding: 0
    background: BorderSurface {
      color: Commons.Color.tooltip.background
      borderSpec: Border.surfaceSpec("tooltip", "border", Commons.Color.tooltip.border, Math.max(1, Style.normalBorderWidth))
      radius: 0
    }
    contentItem: Text {
      textFormat: Text.PlainText
      text: root.tooltipText
      color: Commons.Color.tooltip.text
      font.family: Style.font.family
      font.pixelSize: Style.font.bodySmall
      leftPadding: Style.spacing.controlPaddingX
      rightPadding: Style.spacing.controlPaddingX
      topPadding: Style.spacing.controlPaddingY
      bottomPadding: Style.spacing.controlPaddingY
    }
  }
}
