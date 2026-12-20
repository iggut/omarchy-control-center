import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// Wi-Fi state, the current link, and the scan list. Connecting to a network
// that needs a passphrase hands off to Omarchy's network panel, which owns the
// secret prompt.
Item {
  id: page
  property var host: null

  implicitHeight: scroll.contentHeight

  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: Style.space(6)

    PageHeader {
      width: parent.width
      glyph: host.wifiOn ? Glyphs.wifi : Glyphs.wifiOff
      title: host.t("tab.network")
      detail: !host.wifiOn ? host.t("network.off")
        : host.wifiConnected && host.wifiSsid !== "" ? host.wifiSsid
        : host.t("network.disconnected")
    }

    ToggleRow {
      width: parent.width
      foreground: host.ink
      glyph: host.wifiOn ? Glyphs.wifi : Glyphs.wifiOff
      label: host.t("network.wifi")
      description: host.wifiOn ? host.t("network.wifiOn") : host.t("network.wifiOff")
      checked: host.wifiOn
      onClicked: host.toggleWifi()
    }

    Row {
      width: parent.width
      spacing: Style.space(4)
      visible: host.wiredConnected

      Pill {
        foreground: host.ink
        glyph: Glyphs.signal
        text: host.t("network.wired")
        active: true
      }
    }

    CardSurface {
      width: parent.width
      visible: host.wifiOn && host.wifiConnected
      padding: Style.space(10)
      contentSpacing: Style.space(8)

      Row {
        width: parent.width
        spacing: Style.space(10)

        Rectangle {
          anchors.verticalCenter: parent.verticalCenter
          width: Style.space(36)
          height: width
          radius: Math.max(7, Style.cornerRadius - 5)
          color: Util.alpha(host.accent, 0.16)

          Text {
            anchors.centerIn: parent
            textFormat: Text.PlainText
            text: host.wifiGlyph(host.wifiSignal)
            color: host.accent
            font.family: Style.font.family
            font.pixelSize: Style.font.title
          }
        }

        Column {
          width: Math.max(0, parent.width - Style.space(36) - disconnectButton.width - parent.spacing * 2)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(2)

          Text {
            textFormat: Text.PlainText
            width: parent.width
            text: host.wifiSsid !== "" ? host.wifiSsid : host.t("network.connected")
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.subtitle
            font.bold: true
            elide: Text.ElideRight
          }

          Text {
            textFormat: Text.PlainText
            width: parent.width
            text: host.wifiIp !== "" ? host.wifiIp : host.t("network.noAddress")
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            elide: Text.ElideRight
          }
        }

        Button {
          id: disconnectButton
          anchors.verticalCenter: parent.verticalCenter
          text: host.t("network.disconnect")
          iconText: Glyphs.close
          foreground: host.ink
          bordered: true
          fontSize: Style.font.caption
          iconSize: Style.font.bodySmall
          horizontalPadding: Style.space(8)
          verticalPadding: Style.space(4)
          radius: height / 2
          onClicked: host.disconnectWifi()
        }
      }

      Row {
        spacing: Style.space(5)

        Pill { foreground: host.ink; glyph: Glyphs.signal; active: true; visible: host.wifiSignal >= 0; text: Commons.I18n.formatNumber(host.wifiSignal) + "%" }
        Pill { foreground: host.ink; glyph: Glyphs.wifi; visible: host.wifiBand !== ""; text: host.t("network.band").arg(host.wifiBand) }
      }
    }

    SectionLabel {
      width: parent.width
      visible: host.wifiRows.length > 0
      foreground: host.ink
      text: host.t("network.networks")
    }

    Repeater {
      model: pager.items

      delegate: ListRow {
        required property var modelData
        required property int index
        width: parent.width
        foreground: host.ink
        glyph: host.wifiGlyph(modelData.signal)
        title: modelData.ssid !== "" ? modelData.ssid : host.t("network.hidden")
        subtitle: modelData.connected ? host.t("network.connected")
          : modelData.known ? host.t("network.known")
          : host.t("network.available")
        trailing: Commons.I18n.formatNumber(modelData.signal) + "%"
        active: modelData.connected
        selected: host.wifiCursor === pager.offset + index
        onClicked: host.wifiRowAction(modelData)
      }
    }

    PageStepper {
      id: pager
      host: page.host
      rows: page.host.wifiRows
      capacity: page.host.wifiConnected ? (page.host.wiredConnected ? 2 : 3) : 4
      cursor: page.host.wifiCursor
      onNavigated: function(first) { page.host.wifiCursor = first }
    }

    EmptyState {
      width: parent.width
      topPadding: Style.space(48)
      bottomPadding: Style.space(48)
      visible: !host.wifiOn
      foreground: host.ink
      glyph: Glyphs.wifiOff
      title: host.t("network.off")
      detail: host.t("network.offHint")
    }

    EmptyState {
      width: parent.width
      topPadding: Style.space(48)
      bottomPadding: Style.space(48)
      visible: host.wifiOn && !host.wifiConnected && host.wifiRows.length === 0
      foreground: host.ink
      glyph: Glyphs.wifi
      title: host.t("network.noNetworks")
      detail: host.t("network.noNetworksHint")
    }

    ActionRow {
      width: parent.width
      foreground: host.ink
      glyph: Glyphs.wifi
      text: host.t("network.open")
      onClicked: host.openBuiltin("omarchy.network")
    }
  }
}
