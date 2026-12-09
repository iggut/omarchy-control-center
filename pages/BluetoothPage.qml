import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// Adapter power, connected devices, and remembered devices. Pairing a new
// device stays in Omarchy's Bluetooth panel.
Item {
  id: page
  property var host: null

  readonly property var connected: host ? host.bluetoothGroups.connected : []
  readonly property var known: host ? host.bluetoothGroups.known : []
  readonly property var discovered: host ? host.bluetoothGroups.discovered : []

  PageScroll {
    anchors.fill: parent
    spacing: Style.space(10)

    PageHeader {
      width: parent.width
      glyph: host.bluetoothOn ? Glyphs.bluetooth : Glyphs.bluetoothOff
      title: host.t("tab.bluetooth")
      detail: !host.bluetoothAdapter ? host.t("bluetooth.unavailable")
        : host.bluetoothOn ? host.t("bluetooth.on") : host.t("bluetooth.off")
    }

    Toggle {
      width: parent.width
      foreground: host.ink
      label: host.t("bluetooth.adapter")
      description: host.bluetoothOn ? host.t("bluetooth.on") : host.t("bluetooth.off")
      checked: host.bluetoothOn
      enabled: !!host.bluetoothAdapter
      onClicked: host.toggleBluetooth()
    }

    Text {
      width: parent.width
      visible: connected.length > 0
      textFormat: Text.PlainText
      text: host.t("bluetooth.connected")
      color: host.dimInk
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
      font.bold: true
      font.letterSpacing: 1.1
    }

    Repeater {
      model: connected

      delegate: ListRow {
        required property var modelData
        required property int index
        width: parent.width
        foreground: host.ink
        glyph: Glyphs.bluetoothConnected
        title: modelData.label
        subtitle: host.pendingBluetoothLabel(modelData.address) !== ""
          ? host.pendingBluetoothLabel(modelData.address)
          : host.t("bluetooth.connectedState")
        trailing: modelData.batteryAvailable ? Commons.I18n.formatNumber(Math.round(modelData.battery * 100)) + "%" : ""
        active: true
        selected: host.bluetoothCursor === index
        dimmed: host.pendingBluetoothLabel(modelData.address) !== ""
        onClicked: host.bluetoothRowAction(modelData)
      }
    }

    Text {
      width: parent.width
      visible: known.length > 0
      textFormat: Text.PlainText
      text: host.t("bluetooth.paired")
      color: host.dimInk
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
      font.bold: true
      font.letterSpacing: 1.1
    }

    Repeater {
      model: known

      delegate: ListRow {
        required property var modelData
        required property int index
        width: parent.width
        foreground: host.ink
        glyph: Glyphs.bluetooth
        title: modelData.label
        subtitle: host.pendingBluetoothLabel(modelData.address) !== ""
          ? host.pendingBluetoothLabel(modelData.address)
          : host.t("bluetooth.pairedState")
        trailing: modelData.batteryAvailable ? Commons.I18n.formatNumber(Math.round(modelData.battery * 100)) + "%" : ""
        selected: host.bluetoothCursor === connected.length + index
        dimmed: host.pendingBluetoothLabel(modelData.address) !== ""
        onClicked: host.bluetoothRowAction(modelData)
      }
    }

    Text {
      width: parent.width
      visible: discovered.length > 0
      textFormat: Text.PlainText
      text: host.t("bluetooth.available")
      color: host.dimInk
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
      font.bold: true
      font.letterSpacing: 1.1
    }

    Repeater {
      model: discovered

      delegate: ListRow {
        required property var modelData
        required property int index
        width: parent.width
        foreground: host.ink
        glyph: Glyphs.bluetooth
        title: modelData.label
        subtitle: host.t("bluetooth.availableState")
        trailingGlyph: Glyphs.openExternal
        selected: host.bluetoothCursor === connected.length + known.length + index
        onClicked: host.bluetoothRowAction(modelData)
      }
    }

    EmptyState {
      width: parent.width
      visible: host.bluetoothOn && connected.length === 0 && known.length === 0 && discovered.length === 0
      foreground: host.ink
      glyph: Glyphs.bluetooth
      title: host.t("bluetooth.noDevices")
      detail: host.t("bluetooth.noDevicesHint")
    }

    Row {
      width: parent.width
      spacing: Style.space(8)

      Button {
        width: (parent.width - parent.spacing) / 2
        text: host.bluetoothAdapter && host.bluetoothAdapter.discovering ? host.t("bluetooth.stopScan") : host.t("bluetooth.scan")
        iconText: Glyphs.refresh
        foreground: host.ink
        bordered: true
        selected: host.bluetoothAdapter && host.bluetoothAdapter.discovering
        enabled: host.bluetoothOn
        onClicked: host.toggleBluetoothScan()
      }

      Button {
        width: (parent.width - parent.spacing) / 2
        text: host.t("bluetooth.open")
        iconText: Glyphs.bluetooth
        foreground: host.ink
        bordered: true
        onClicked: host.openBuiltin("omarchy.bluetooth")
      }
    }
  }
}
