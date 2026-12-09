import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// Battery, power profiles, and the way into Omarchy's power panel.
Item {
  id: page
  property var host: null

  PageScroll {
    anchors.fill: parent
    spacing: Style.space(10)

    PageHeader {
      width: parent.width
      glyph: host.batteryGlyph()
      title: host.t("tab.power")
      detail: host.profileLabel !== "" ? host.profileLabel
        : host.batteryPercent >= 0 ? Commons.I18n.formatNumber(host.batteryPercent) + "%"
        : ""
    }

    CardSurface {
      width: parent.width
      padding: Style.space(12)

      Row {
        width: parent.width
        spacing: Style.space(14)
        visible: host.batteryPresent

        BatteryRing {
          width: Style.space(84)
          height: width
          value: host.batteryPercent / 100
          ringColor: host.batteryPercent <= 15 && host.onBattery ? host.urgent : host.accent
          anchors.verticalCenter: parent.verticalCenter
        }

        Column {
          width: Math.max(0, parent.width - Style.space(84) - parent.spacing)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(2)

          Text {
            textFormat: Text.PlainText
            text: Commons.I18n.formatNumber(host.batteryPercent) + "%"
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.displayLarge
            font.bold: true
          }

          Text {
            textFormat: Text.PlainText
            text: host.batteryStateLabel
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.subtitle
          }

          Text {
            textFormat: Text.PlainText
            visible: text !== ""
            text: host.batteryTimeLabel
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }
        }
      }

      Row {
        width: parent.width
        spacing: Style.space(4)
        visible: host.batteryPresent && (host.batteryHealthText !== "" || host.batteryCyclesText !== "")

        Pill {
          foreground: host.ink
          glyph: Glyphs.battery
          visible: host.batteryHealthText !== ""
          text: host.t("power.health").arg(host.batteryHealthText)
        }

        Pill {
          foreground: host.ink
          glyph: Glyphs.refresh
          visible: host.batteryCyclesText !== ""
          text: host.t("power.cycles").arg(host.batteryCyclesText)
        }
      }

      Row {
        width: parent.width
        spacing: Style.space(12)
        visible: !host.batteryPresent

        Text {
          textFormat: Text.PlainText
          text: Glyphs.plug
          color: host.accent
          font.family: Style.font.family
          font.pixelSize: Style.font.display
          anchors.verticalCenter: parent.verticalCenter
        }

        Column {
          width: Math.max(0, parent.width - Style.font.display - parent.spacing)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(2)

          Text {
            textFormat: Text.PlainText
            text: host.t("power.noBattery")
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.subtitle
            font.bold: true
          }

          Text {
            textFormat: Text.PlainText
            width: parent.width
            text: host.t("power.wallPower")
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            wrapMode: Text.WordWrap
          }
        }
      }

      Toggle {
        width: parent.width
        visible: host.batteryLimitSupported
        foreground: host.ink
        label: host.t("power.chargeLimit")
        description: host.batteryLimitOn && host.batteryThresholdText !== ""
          ? host.t("power.chargeLimitAt").arg(host.batteryThresholdText)
          : host.t("power.chargeLimitHint")
        checked: host.batteryLimitOn
        onClicked: host.toggleBatteryLimit()
      }
    }

    Text {
      width: parent.width
      textFormat: Text.PlainText
      text: host.t("power.profiles")
      color: host.dimInk
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
      font.bold: true
      font.letterSpacing: 1.1
    }

    Repeater {
      model: host.profileOptions

      delegate: ListRow {
        required property var modelData
        width: parent.width
        foreground: host.ink
        glyph: modelData.id === "power-saver" ? Glyphs.batteryLow
          : modelData.id === "performance" ? Glyphs.lightning
          : Glyphs.batteryMedium
        title: modelData.label
        active: host.profileId === modelData.id
        trailingGlyph: host.profileId === modelData.id ? Glyphs.check : ""
        onClicked: host.setProfile(modelData.id)
      }
    }

    Toggle {
      width: parent.width
      foreground: host.ink
      label: host.t("caffeine.title")
      description: host.caffeineOn ? host.t("caffeine.on") : host.t("caffeine.off")
      checked: host.caffeineOn
      onClicked: host.toggleCaffeine()
    }

    Button {
      width: parent.width
      text: host.t("power.open")
      iconText: Glyphs.power
      foreground: host.ink
      bordered: true
      leftAlign: true
      onClicked: host.openBuiltin("omarchy.power")
    }
  }
}
