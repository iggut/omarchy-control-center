import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../Glyphs.js" as Glyphs

// Keep long lists bounded without dropping entries or changing the panel size.
Item {
  id: root
  required property var host
  required property var rows
  required property int capacity
  property int cursor: -1
  property int current: 0
  readonly property int count: Math.ceil(rows.length / capacity)
  readonly property int offset: current * capacity
  readonly property var items: rows.slice(offset, offset + capacity)
  signal navigated(int first)
  width: parent.width
  implicitHeight: controls.implicitHeight
  visible: count > 1
  onCountChanged: current = Math.max(0, Math.min(current, count - 1))
  onCursorChanged: if (cursor >= 0 && cursor < rows.length) current = Math.floor(cursor / capacity)

  function move(delta) {
    current = Math.max(0, Math.min(current + delta, count - 1))
    navigated(offset)
  }

  Row {
    id: controls
    anchors.horizontalCenter: parent.horizontalCenter
    spacing: Style.space(6)

    RoundButton {
      glyph: Glyphs.chevronLeft
      size: Style.space(26)
      tooltipText: root.host.t("pager.previous")
      foreground: root.host.ink
      enabled: root.current > 0
      onClicked: root.move(-1)
    }

    Rectangle {
      anchors.verticalCenter: parent.verticalCenter
      width: positionLabel.implicitWidth + Style.space(18)
      height: Style.space(26)
      radius: height / 2
      color: Util.alpha(root.host.ink, 0.045)

      Text {
        id: positionLabel
        anchors.centerIn: parent
        textFormat: Text.PlainText
        text: root.host.t("pager.position").arg(Commons.I18n.formatNumber(root.current + 1)).arg(Commons.I18n.formatNumber(root.count))
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        color: root.host.dimInk
      }
    }

    RoundButton {
      glyph: Glyphs.chevronRight
      size: Style.space(26)
      tooltipText: root.host.t("pager.next")
      foreground: root.host.ink
      enabled: root.current + 1 < root.count
      onClicked: root.move(1)
    }
  }
}
