import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// Battery, power profiles, keep awake, live system telemetry, and machine info.
Item {
  id: page
  property var host: null

  implicitHeight: scroll.contentHeight

  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: Style.space(8)

    PageHeader {
      width: parent.width
      glyph: host.batteryGlyph()
      title: host.t("tab.power")
      detail: host.batteryPresent ? host.profileLabel : host.t("power.wallPower")
      trailing: RoundButton {
        glyph: Glyphs.openExternal
        tooltipText: page.host.t("power.open")
        onClicked: page.host.openBuiltin("omarchy.power")
      }
    }

    CardSurface {
      width: parent.width
      visible: host.batteryPresent
      padding: Style.space(12)
      contentSpacing: Style.space(8)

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
        spacing: Style.space(5)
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

    }

    ToggleRow {
      width: parent.width
      visible: host.batteryLimitSupported
      foreground: host.ink
      glyph: Glyphs.batteryCharging
      label: host.t("power.chargeLimit")
      description: host.batteryLimitOn && host.batteryThresholdText !== ""
        ? host.t("power.chargeLimitAt").arg(host.batteryThresholdText)
        : host.t("power.chargeLimitHint")
      checked: host.batteryLimitOn
      onClicked: host.toggleBatteryLimit()
    }

    SectionLabel {
      width: parent.width
      foreground: host.ink
      text: host.t("power.profiles")
    }

    Row {
      width: parent.width
      spacing: Style.space(6)
      Repeater {
        model: host.profileOptions
        delegate: ChoiceButton {
          required property var modelData
          width: (parent.width - parent.spacing * (host.profileOptions.length - 1)) / host.profileOptions.length
          foreground: host.ink
          glyph: modelData.id === "power-saver" ? Glyphs.leaf
            : modelData.id === "performance" ? Glyphs.speedometer : Glyphs.gauge
          text: modelData.label
          active: host.profileId === modelData.id
          onClicked: host.setProfile(modelData.id)
        }
      }
    }

    ToggleRow {
      width: parent.width
      foreground: host.ink
      glyph: Glyphs.coffee
      label: host.t("caffeine.title")
      description: host.caffeineOn ? host.t("caffeine.on") : host.t("caffeine.off")
      checked: host.caffeineOn
      onClicked: host.toggleCaffeine()
    }

    SectionLabel {
      width: parent.width
      foreground: host.ink
      text: host.t("system.section")
    }

    Grid {
      id: statsGrid
      width: parent.width
      columns: width < Style.space(548) ? 1 : 2
      spacing: Style.space(8)
      readonly property real cellWidth: (width - spacing * (columns - 1)) / columns

      CardSurface {
        width: statsGrid.cellWidth
        padding: Style.space(10)
        contentSpacing: Style.space(6)

        StatBar {
          width: parent.width
          foreground: host.ink
          fillColor: host.accent
          label: host.t("system.cpu")
          valueText: host.cpuPercent < 0 ? "--" : Commons.I18n.formatNumber(host.cpuPercent) + "%"
          value: Math.max(0, host.cpuPercent) / 100
        }

        Sparkline {
          width: parent.width
          height: Style.space(28)
          values: host.cpuHistory
          lineColor: host.accent
        }

        Text {
          width: parent.width
          visible: text !== ""
          textFormat: Text.PlainText
          text: host.cpuModel
          color: host.dimInk
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
          elide: Text.ElideRight
        }

        StatBar {
          width: parent.width
          foreground: host.ink
          fillColor: host.accent
          label: host.t("system.memory")
          valueText: host.memoryText
          value: host.memPercent / 100
        }

        Item {
          width: parent.width
          height: Math.max(netGlyph.implicitHeight, netLabel.implicitHeight, netValue.implicitHeight)

          Text {
            id: netGlyph
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: Glyphs.signal
            color: host.accent
            font.family: Style.font.family
            font.pixelSize: Style.font.body
            width: Style.space(20)
          }

          Text {
            id: netLabel
            anchors.left: netGlyph.right
            anchors.leftMargin: Style.space(6)
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: host.t("system.network")
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }

          Text {
            id: netValue
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: "↓ " + host.formatRate(host.netRxRate) + "   ↑ " + host.formatRate(host.netTxRate)
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            font.bold: true
          }
        }

        Sparkline {
          width: parent.width
          height: Style.space(26)
          values: host.netHistory
          maximum: host.netPeak
          lineColor: host.accent
        }
      }

      CardSurface {
        width: statsGrid.cellWidth
        padding: Style.space(10)
        contentSpacing: Style.space(10)

        Repeater {
          model: [
            { glyph: Glyphs.devices, label: host.t("system.os"), value: host.osName },
            { glyph: Glyphs.chip, label: host.t("system.kernel"), value: host.kernelVersion },
            { glyph: Glyphs.monitor, label: host.t("system.host"), value: host.hostName },
            { glyph: Glyphs.clock, label: host.t("system.uptime"), value: host.uptimeText },
            { glyph: Glyphs.speedometer, label: host.t("system.load"), value: host.loadText }
          ]

          delegate: Item {
            required property var modelData
            width: parent.width
            height: Math.max(infoGlyph.implicitHeight, infoLabel.implicitHeight, infoValue.implicitHeight)

            Text {
              id: infoGlyph
              anchors.left: parent.left
              anchors.verticalCenter: parent.verticalCenter
              textFormat: Text.PlainText
              text: modelData ? String(modelData.glyph || "") : ""
              color: host.accent
              font.family: Style.font.family
              font.pixelSize: Style.font.body
              width: Style.space(20)
            }

            Text {
              id: infoLabel
              anchors.left: infoGlyph.right
              anchors.leftMargin: Style.space(6)
              anchors.verticalCenter: parent.verticalCenter
              textFormat: Text.PlainText
              text: modelData ? String(modelData.label || "") : ""
              color: host.dimInk
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
            }

            Text {
              id: infoValue
              anchors.right: parent.right
              anchors.verticalCenter: parent.verticalCenter
              textFormat: Text.PlainText
              text: modelData ? String(modelData.value || "") : ""
              color: host.ink
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              font.bold: true
              elide: Text.ElideRight
              width: Math.max(0, parent.width - infoLabel.width - infoGlyph.width - Style.space(18))
              horizontalAlignment: Text.AlignRight
            }
          }
        }

        Text {
          width: parent.width
          topPadding: Style.space(2)
          textFormat: Text.PlainText
          text: host.t("system.liveHint")
          color: host.dimInk
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
        }
      }
    }
  }
}
