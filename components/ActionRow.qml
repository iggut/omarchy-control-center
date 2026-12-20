import QtQuick
import QtQuick.Controls
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../Glyphs.js" as Glyphs

// Full-width link row: accent icon tile, label, trailing chevron. The card's
// counterpart to a list row, used for the jump into Omarchy's own panels.
BorderSurface {
  id: root

  property color foreground: Commons.Color.popups.text
  property string glyph: ""
  property string text: ""
  property string tooltipText: ""
  signal clicked()

  readonly property bool hot: mouse.containsMouse && enabled
  readonly property color accentColor: Commons.Color.accent

  implicitWidth: Style.space(240)
  implicitHeight: Style.space(44)
  radius: Style.cornerRadius
  color: hot ? Util.alpha(foreground, 0.09) : Util.alpha(foreground, 0.05)
  borderSpec: Border.flat(hot ? Util.alpha(foreground, 0.14) : Util.alpha(foreground, 0.075), Math.max(1, Style.space(1)))
  opacity: enabled ? 1 : 0.5

  Behavior on color { ColorAnimation { duration: Style.duration(120) } }

  Row {
    id: content
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    anchors.leftMargin: Style.space(9)
    anchors.rightMargin: Style.space(10)
    spacing: Style.space(9)

    Rectangle {
      width: Style.space(28)
      height: width
      anchors.verticalCenter: parent.verticalCenter
      radius: Math.max(6, Style.cornerRadius - 6)
      color: Util.alpha(root.accentColor, 0.18)

      Text {
        anchors.centerIn: parent
        textFormat: Text.PlainText
        text: root.glyph
        color: root.accentColor
        font.family: Style.font.family
        font.pixelSize: Style.font.title
      }
    }

    Text {
      anchors.verticalCenter: parent.verticalCenter
      width: Math.max(0, parent.width - Style.space(28) - chevron.implicitWidth - parent.spacing * 2)
      textFormat: Text.PlainText
      text: root.text
      color: root.foreground
      font.family: Style.font.family
      font.pixelSize: Style.font.body
      elide: Text.ElideRight
    }

    Text {
      id: chevron
      anchors.verticalCenter: parent.verticalCenter
      textFormat: Text.PlainText
      text: Glyphs.chevronRight
      color: Util.alpha(root.foreground, root.hot ? 0.7 : 0.38)
      font.family: Style.font.family
      font.pixelSize: Style.font.bodySmall
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    onClicked: root.clicked()
  }

  ToolTip {
    visible: root.tooltipText !== "" && mouse.containsMouse
    text: root.tooltipText
    delay: 500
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
