import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// Machine facts and live CPU / memory, read from /proc while the tab is open.
Item {
  id: page
  property var host: null

  implicitHeight: scroll.contentHeight

  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: Style.space(7)

    PageHeader {
      width: parent.width
      glyph: Glyphs.chart
      title: host.t("tab.system")
      detail: host.hostName
    }

    CardSurface {
      width: parent.width
      padding: Style.space(10)
      contentSpacing: Style.space(4)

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
    }

    CardSurface {
      width: parent.width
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
        height: Style.space(42)
        values: host.cpuHistory
        lineColor: host.accent
      }

      Text {
        width: parent.width
        textFormat: Text.PlainText
        text: host.cpuModel
        color: host.dimInk
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        elide: Text.ElideRight
      }
    }

    CardSurface {
      width: parent.width
      padding: Style.space(10)
      contentSpacing: Style.space(6)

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
        height: Style.space(42)
        values: host.netHistory
        maximum: host.netPeak
        lineColor: host.accent
      }
    }

    CardSurface {
      width: parent.width
      padding: Style.space(10)
      contentSpacing: Style.space(6)

      StatBar {
        width: parent.width
        foreground: host.ink
        fillColor: host.accent
        label: host.t("system.memory")
        valueText: host.memoryText
        value: host.memPercent / 100
      }

      Text {
        width: parent.width
        textFormat: Text.PlainText
        text: host.t("system.liveHint")
        color: Util.alpha(host.ink, 0.45)
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }
    }
  }
}
