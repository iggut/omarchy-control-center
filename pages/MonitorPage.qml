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

  PageScroll {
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
      padding: Style.space(10)
      contentSpacing: Style.space(6)

      Item {
        width: parent.width
        height: Math.max(nightGlyph.implicitHeight, nightLabel.implicitHeight, nightToggle.implicitHeight)

        Text {
          id: nightGlyph
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: host.nightlightOn ? Glyphs.night : Glyphs.sun
          color: host.nightlightOn ? host.accent : host.ink
          font.family: Style.font.family
          font.pixelSize: Style.font.title
        }

        Text {
          id: nightLabel
          anchors.left: nightGlyph.right
          anchors.leftMargin: Style.space(6)
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: host.t("monitor.nightLight")
          color: host.dimInk
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
        }

        Button {
          id: nightToggle
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          iconText: host.nightlightOn ? Glyphs.night : Glyphs.sun
          tooltipText: host.t("shortcut.nightlight")
          foreground: host.ink
          selected: host.nightlightOn
          onClicked: host.toggleNightlight()
        }
      }

      Text {
        width: parent.width
        textFormat: Text.PlainText
        text: host.nightlightOn ? host.t("nightlight.on") : host.t("nightlight.off")
        color: host.dimInk
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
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
