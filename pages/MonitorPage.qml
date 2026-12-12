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

      Item {
        width: parent.width
        height: Math.max(brightGlyph.implicitHeight, brightPercent.implicitHeight)

        Text {
          id: brightGlyph
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: Glyphs.brightness
          color: host.accent
          font.family: Style.font.family
          font.pixelSize: Style.font.display
        }

        Text {
          id: brightPercent
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: Commons.I18n.formatNumber(host.brightnessPercent) + "%"
          color: host.ink
          font.family: Style.font.family
          font.pixelSize: Style.font.displayLarge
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

    CardSurface {
      width: parent.width
      padding: Style.space(16)
      contentSpacing: Style.space(12)

      Item {
        width: parent.width
        height: Style.space(host.brightnessAvailable ? 74 : 244)
        Rectangle {
          anchors.centerIn: parent
          width: Math.min(parent.height * 0.86, Style.space(136))
          height: width
          radius: width / 2
          color: host.litFill
          Text {
            anchors.centerIn: parent
            textFormat: Text.PlainText
            text: host.nightlightOn ? Glyphs.night : Glyphs.sun
            color: host.accent
            font.family: Style.font.family
            font.pixelSize: Math.round(parent.width * 0.53)
          }
        }
      }

      Toggle {
        width: parent.width
        foreground: host.ink
        label: host.t("monitor.nightLight")
        description: host.t(host.nightlightOn ? "nightlight.on" : "nightlight.off")
        checked: host.nightlightOn
        onClicked: host.toggleNightlight()
      }
    }

    Button {
      width: parent.width
      text: host.t("monitor.open")
      iconText: Glyphs.monitor
      foreground: host.ink
      bordered: true
      leftAlign: true
      onClicked: host.openBuiltin("omarchy.monitor")
    }
  }
}
