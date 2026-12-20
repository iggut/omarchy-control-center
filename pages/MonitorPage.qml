import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// Display settings that make sense from the bar: brightness when the focused
// display has a writable backlight, and night-light warmth through Omarchy's
// night-light service. Arrangement and resolution stay in the monitor panel.
Item {
  id: page
  property var host: null

  implicitHeight: scroll.contentHeight

  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: Style.space(10)

    PageHeader {
      width: parent.width
      glyph: host.nightlightOn ? Glyphs.night : Glyphs.brightness
      title: host.t("tab.monitor")
      detail: host.focusedMonitor !== "" ? host.focusedMonitor : ""
    }

    CardSurface {
      width: parent.width
      visible: host.brightnessAvailable
      padding: Style.space(12)
      contentSpacing: Style.space(8)

      Item {
        width: parent.width
        height: Style.space(34)

        Rectangle {
          id: brightIcon
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          width: Style.space(34)
          height: width
          radius: Math.max(6, Style.cornerRadius - 6)
          color: Util.alpha(host.accent, 0.16)

          Text {
            anchors.centerIn: parent
            textFormat: Text.PlainText
            text: Glyphs.brightness
            color: host.accent
            font.family: Style.font.family
            font.pixelSize: Style.font.title
          }
        }

        Text {
          anchors.left: brightIcon.right
          anchors.leftMargin: Style.space(9)
          anchors.right: brightPercent.left
          anchors.rightMargin: Style.space(9)
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: host.t("monitor.brightness")
          color: host.ink
          font.family: Style.font.family
          font.pixelSize: Style.font.body
          font.bold: true
          elide: Text.ElideRight
        }

        Text {
          id: brightPercent
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: Commons.I18n.formatNumber(host.brightnessPercent) + "%"
          color: host.ink
          font.family: Style.font.family
          font.pixelSize: Style.font.title
          font.bold: true
        }
      }

      PanelSlider {
        bar: host.bar
        width: parent.width
        minimum: 1
        maximum: 100
        step: 1
        integer: true
        value: host.brightnessPercent
        trackColor: Util.alpha(host.ink, 0.12)
        fillColor: host.accent
        knobColor: host.accent
        Accessible.name: host.t("monitor.brightness")
        onMoved: function(v) { host.previewBrightness(v) }
        onReleased: function(v) { host.commitBrightness(v) }
      }

      Text {
        width: parent.width
        textFormat: Text.PlainText
        text: host.t("monitor.hint")
        color: host.dimInk
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        wrapMode: Text.WordWrap
      }
    }

    ToggleRow {
      width: parent.width
      foreground: host.ink
      glyph: host.nightlightOn ? Glyphs.night : Glyphs.sun
      label: host.t("monitor.nightLight")
      description: host.t(host.nightlightOn ? "nightlight.on" : "nightlight.off")
      checked: host.nightlightOn
      onClicked: host.toggleNightlight()
    }

    ActionRow {
      width: parent.width
      foreground: host.ink
      glyph: Glyphs.monitor
      text: host.t("monitor.open")
      onClicked: host.openBuiltin("omarchy.monitor")
    }
  }
}
