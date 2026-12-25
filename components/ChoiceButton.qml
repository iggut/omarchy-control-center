import QtQuick
import QtQuick.Controls
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Choice tile: a glyph over a label (profile pickers), or a compact pill with
// just the label when `compact` is set. `active` fills it with a soft accent
// tint and border instead of the neutral surface.
Item {
  id: root

  property string glyph: ""
  property string text: ""
  property bool active: false
  property bool compact: false
  property string tooltipText: ""
  property color foreground: Commons.Color.popups.text
  property color accent: Commons.Color.accent
  signal clicked()
  signal rightClicked()

  readonly property bool hot: mouse.containsMouse
  readonly property color accentColor: accent

  TextMetrics {
    id: compactMetrics
    font.family: Style.font.family
    font.pixelSize: Style.font.caption
    font.bold: true
    text: root.text
  }

  implicitWidth: compact ? Math.ceil(compactMetrics.advanceWidth) + (glyph !== "" ? Style.space(17) : 0) + Style.space(22) : Style.space(92)
  implicitHeight: compact ? Style.space(26) : Style.space(46)

  Rectangle {
    anchors.fill: parent
    radius: root.compact ? height / 2 : Math.max(8, Style.cornerRadius - 2)
    color: root.active ? Util.alpha(root.accentColor, 0.14)
      : root.hot ? Util.alpha(root.foreground, 0.09)
      : Util.alpha(root.foreground, 0.05)
    border.width: Math.max(1, Style.space(1))
    border.color: root.active ? Util.alpha(root.accentColor, 0.32)
      : root.hot ? Util.alpha(root.foreground, 0.14)
      : Util.alpha(root.foreground, 0.07)

    Behavior on color { ColorAnimation { duration: Style.duration(120) } }

    Row {
      visible: root.compact
      anchors.centerIn: parent
      spacing: Style.space(5)

      Text {
        visible: root.glyph !== ""
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        text: root.glyph
        color: root.active ? root.accentColor : root.foreground
        font.family: Style.font.family
        font.pixelSize: Style.font.bodySmall
      }

      Text {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.min(implicitWidth, Math.max(0, root.width - Style.space(10) - (root.glyph !== "" ? Style.space(17) : 0)))
        textFormat: Text.PlainText
        text: root.text
        color: root.active ? root.accentColor : root.foreground
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        font.bold: root.active
        elide: Text.ElideRight
      }
    }

    Column {
      visible: !root.compact
      anchors.centerIn: parent
      width: root.width - Style.space(8)
      spacing: Style.space(2)

      Text {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.glyph !== ""
        textFormat: Text.PlainText
        text: root.glyph
        color: root.active ? root.accentColor : Util.alpha(root.foreground, 0.8)
        font.family: Style.font.family
        font.pixelSize: Style.font.title
      }

      Text {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        textFormat: Text.PlainText
        text: root.text
        color: root.active ? root.accentColor : root.foreground
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        font.bold: root.active
        elide: Text.ElideRight
      }
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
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
