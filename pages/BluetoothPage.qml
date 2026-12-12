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

  implicitHeight: scroll.contentHeight

  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: Style.space(8)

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

    Repeater {
      model: devices.items
      delegate: ListRow {
        required property var modelData
        required property int index
        readonly property int position: devices.offset + index
        readonly property bool paired: position < connected.length + known.length
        width: parent.width
        foreground: host.ink
        active: position < connected.length
        glyph: active ? Glyphs.bluetoothConnected : Glyphs.bluetooth
        title: modelData.label
        subtitle: host.pendingBluetoothLabel(modelData.address) || host.t(active ? "bluetooth.connectedState" : paired ? "bluetooth.pairedState" : "bluetooth.availableState")
        trailing: modelData.batteryAvailable ? Commons.I18n.formatNumber(Math.round(modelData.battery * 100)) + "%" : ""
        trailingGlyph: paired ? "" : Glyphs.openExternal
        selected: host.bluetoothCursor === position
        dimmed: host.pendingBluetoothLabel(modelData.address) !== ""
        onClicked: host.bluetoothRowAction(modelData)
      }
    }

    PageStepper {
      id: devices
      host: page.host
      rows: page.host.bluetoothFlatRows
      capacity: 5
      cursor: page.host.bluetoothCursor
      onNavigated: function(first) { page.host.bluetoothCursor = first }
    }

    EmptyState {
      width: parent.width
      topPadding: Style.space(88)
      bottomPadding: Style.space(88)
      visible: !devices.rows.length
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
