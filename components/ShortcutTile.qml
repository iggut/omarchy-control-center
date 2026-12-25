import QtQuick
import qs.Commons
import qs.Commons as Commons
import "../Glyphs.js" as Glyphs

Rectangle {
  id: tile
  required property var host
  required property string shortcut
  required property int position
  readonly property bool lit: host.shortcutLit(shortcut)
  readonly property bool focused: host.shortcutFocus && position === host.shortcutCursor
  readonly property string target: host.shortcutPage(shortcut)
  readonly property bool hasDetail: ["wifi", "bluetooth", "audio", "dnd", "power", "caffeine"].indexOf(shortcut) >= 0
    && host.tabIds.indexOf(target) >= 0
  readonly property bool tight: width < Style.space(130)
  readonly property string title: shortcut === "dnd" ? host.t("home.dnd")
    : shortcut === "caffeine" ? host.t("caffeine.title") : host.t("shortcut." + shortcut)
  readonly property string detail: {
    if (shortcut === "wifi" && host.wifiOn)
      return host.wifiConnected ? host.wifiSsid || host.t("network.connected") : host.t("network.disconnected")
    if (shortcut === "bluetooth") {
      if (!host.bluetoothAdapter) return host.t("home.unavailable")
      var devices = host.bluetoothGroups.connected
      if (devices.length) return devices.length === 1 ? devices[0].label : host.tn("bluetooth.count", devices.length).arg(Commons.I18n.formatNumber(devices.length))
    }
    if (shortcut === "audio") return host.outputPercent < 0 ? host.t("home.unavailable")
      : host.outputMuted ? host.t("audio.muted") : Commons.I18n.formatNumber(host.outputPercent) + "%"
    if (shortcut === "power") return host.profileLabel
    if (shortcut === "appearance") return host.themeName
    if (shortcut === "media") return host.activePlayerLabel || host.t("home.nothingPlaying")
    if (shortcut === "time") return host.now.toLocaleTimeString(host.formatLocale, "HH:mm")
    if (shortcut === "weather" && host.temperature) return host.temperature
    if (shortcut === "display" && host.brightnessAvailable) return Commons.I18n.formatNumber(host.brightnessPercent) + "%"
    if (["time", "display", "session", "weather"].indexOf(shortcut) !== -1) return host.t("command.open")
    return host.t(lit ? "home.on" : "home.off")
  }
  function activate(secondary) {
    host.shortcutCursor = position
    host.shortcutFocus = false
    host.activateShortcut(shortcut, secondary)
  }
  radius: Style.cornerRadius
  color: lit ? Util.alpha(host.accent, hover.hovered ? 0.23 : 0.155)
    : hover.hovered ? host.surfaceRaised : host.surface
  border.width: focused ? Math.max(2, Style.space(2)) : Math.max(1, Style.space(1))
  border.color: focused ? host.accent : lit ? Util.alpha(host.accent, 0.28) : host.hairline
  Behavior on color { ColorAnimation { duration: Style.duration(120); easing.type: Easing.OutCubic } }
  HoverHandler { id: hover }
  MouseArea {
    anchors.fill: parent
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    Accessible.role: Accessible.Button
    Accessible.name: tile.title + " " + tile.detail
    onClicked: function(event) { tile.activate(event.button === Qt.RightButton) }
  }

  Rectangle {
    id: symbol
    anchors.verticalCenter: parent.verticalCenter
    anchors.left: tile.host.showShortcutLabels ? parent.left : undefined
    anchors.horizontalCenter: tile.host.showShortcutLabels ? undefined : parent.horizontalCenter
    anchors.leftMargin: Style.space(tile.tight ? 6 : 10)
    width: Style.space(tile.tight ? 25 : 32)
    height: width
    radius: width / 2
    color: tile.lit ? tile.host.accent : Util.alpha(tile.host.ink, 0.075)
    Text {
      anchors.centerIn: parent
      textFormat: Text.PlainText
      text: tile.host.shortcutGlyph(tile.shortcut)
      color: tile.lit ? tile.host.accentInk : tile.host.ink
      font.family: Style.font.family
      font.pixelSize: tile.tight ? Style.font.title : Style.font.iconLarge
    }
  }
  Column {
    visible: tile.host.showShortcutLabels
    anchors.verticalCenter: parent.verticalCenter
    anchors.left: symbol.right
    anchors.leftMargin: Style.space(tile.tight ? 5 : 9)
    anchors.right: parent.right
    anchors.rightMargin: Style.space(tile.hasDetail ? (tile.tight ? 18 : 23) : 5)
    spacing: Style.space(2)
    Text {
      width: parent.width
      textFormat: Text.PlainText
      text: tile.title
      color: tile.host.ink
      font.family: Style.font.family
      font.pixelSize: Style.font.body
      font.bold: true
      minimumPixelSize: Style.space(9)
      fontSizeMode: Text.HorizontalFit
      elide: Text.ElideRight
    }
    Text {
      width: parent.width
      textFormat: Text.PlainText
      text: tile.detail
      color: tile.lit ? Qt.tint(tile.host.accent, Util.alpha(tile.host.ink, 0.25)) : tile.host.dimInk
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
      elide: Text.ElideRight
    }
  }
  RoundButton {
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    anchors.rightMargin: Style.space(1)
    visible: tile.hasDetail
    quiet: true
    size: Style.space(tile.tight ? 20 : 24)
    glyph: Commons.I18n.rightToLeft ? Glyphs.chevronLeft : Glyphs.chevronRight
    foreground: tile.host.dimInk
    tooltipText: visible ? tile.host.t("tab." + tile.target) : ""
    Accessible.name: tooltipText
    onClicked: tile.activate(true)
    onRightClicked: tile.activate(true)
  }
}
