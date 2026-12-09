import QtQuick
import qs.Commons
import qs.Commons as Commons

// Label, value, and a thin filled track. `value` is 0..1.
Item {
  id: root

  property color foreground: Commons.Color.popups.text
  property color fillColor: Commons.Color.accent
  property string label: ""
  property string valueText: ""
  property real value: 0

  implicitHeight: labels.implicitHeight + track.height + Style.space(6)

  Row {
    id: labels
    width: parent.width
    spacing: Style.space(6)

    Text {
      textFormat: Text.PlainText
      text: root.label
      color: Util.alpha(root.foreground, 0.8)
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
      elide: Text.ElideRight
      width: Math.max(0, parent.width - valueLabel.width - parent.spacing)
    }

    Text {
      id: valueLabel
      textFormat: Text.PlainText
      text: root.valueText
      color: root.foreground
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
      font.bold: true
    }
  }

  Rectangle {
    id: track
    anchors.top: labels.bottom
    anchors.topMargin: Style.space(4)
    width: parent.width
    height: Style.space(6)
    radius: height / 2
    color: Util.alpha(root.foreground, 0.14)

    Rectangle {
      height: parent.height
      radius: parent.radius
      color: root.fillColor
      width: parent.width * Math.max(0, Math.min(1, Number(root.value) || 0))
      Behavior on width { NumberAnimation { duration: Style.duration(220); easing.type: Easing.OutCubic } }
    }
  }
}
