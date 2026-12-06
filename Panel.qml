import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Glyphs.js" as Glyphs
import "Sanitize.js" as Sanitize

// Noctalia's control center, in Omarchy's theme: a sidebar of the same
// jobs (home, media, weather, wallpaper, time, audio, network, bluetooth,
// power, session) and a home page of status cards plus shortcut toggles.
// Deep lists stay in Omarchy's own panels; this one drives them.
Panel {
  id: root
  moduleName: "iggut.control-center"
  ipcTarget: "iggut.control-center"
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null
  property bool preload: false
  readonly property var barIdentity: hostWidget || root

  property string tab: "home"
  property int shortcutCursor: 0
  property string armedAction: ""
  property string weatherLine: ""
  property string wifiSsid: ""
  property string wifiIp: ""
  property int wifiSignal: -1
  property string wifiBand: ""
  property bool wifiConnected: false
  property string themeName: ""
  property int wallpaperToken: 0
  property string shownWallpaper: ""

  readonly property var tabIds: ["home", "media", "weather", "wallpaper", "time", "audio", "network", "bluetooth", "power", "session"]
  readonly property var shortcutIds: ["wifi", "bluetooth", "nightlight", "dnd", "caffeine", "audio", "media", "weather", "wallpaper", "time", "power", "session"]
  readonly property var formatLocale: Qt.locale(Commons.I18n.formatLocale)
  property date now: new Date()

  readonly property string stateRoot: {
    var stateHome = Quickshell.env("XDG_STATE_HOME")
    if (!stateHome) stateHome = (Quickshell.env("HOME") || "") + "/.local/state"
    return stateHome + "/omarchy/current"
  }
  readonly property string wallpaperPath: stateRoot + "/background"
  readonly property string userName: Sanitize.plain(Quickshell.env("USER") || "", 32)

  readonly property var mediaService: serviceFor("omarchy.media")
  readonly property var notificationService: serviceFor("omarchy.notifications")
  readonly property var nightlightService: serviceFor("omarchy.nightlight")
  readonly property var idleService: serviceFor("omarchy.idle")
  readonly property var batteryService: serviceFor("omarchy.battery")
  readonly property var activePlayer: mediaService ? mediaService.activePlayer : null
  readonly property bool hasMedia: !!(mediaService && mediaService.hasMedia)
  readonly property bool mediaPlaying: !!(activePlayer && activePlayer.isPlaying)
  readonly property string trackTitle: Sanitize.plain(activePlayer ? (activePlayer.trackTitle || "") : "", 80)
  readonly property string trackArtist: Sanitize.plain(activePlayer ? (activePlayer.trackArtist || "") : "", 80)
  readonly property string artSource: localArt(activePlayer ? activePlayer.trackArtUrl : "")

  readonly property var audioSink: Pipewire.defaultAudioSink
  readonly property bool outputMuted: !!(audioSink && audioSink.audio && audioSink.audio.muted)
  readonly property int outputPercent: audioSink && audioSink.audio ? Math.round(Math.max(0, Number(audioSink.audio.volume) || 0) * 100) : -1

  readonly property bool wifiOn: Networking.wifiEnabled === true
  readonly property var bluetoothAdapter: Bluetooth.defaultAdapter
  readonly property bool bluetoothOn: !!(bluetoothAdapter && bluetoothAdapter.enabled)
  readonly property var bluetoothSnapshot: bluetoothReadout()
  readonly property bool nightlightOn: !!(nightlightService && nightlightService.enabled)
  readonly property bool dndOn: !!(notificationService && notificationService.doNotDisturb)
  readonly property bool caffeineOn: !!(idleService && idleService.stayAwake)

  readonly property int batteryPercent: {
    var device = UPower.displayDevice
    if (!device || !device.isPresent) return -1
    return Math.round(Math.max(0, Math.min(1, Number(device.percentage) || 0)) * 100)
  }
  readonly property bool onBattery: UPower.onBattery === true
  readonly property string profileId: {
    var name = batteryService ? String(batteryService.activePowerProfile || "") : ""
    if (name === "power-saver" || name === "balanced" || name === "performance") return name
    return ""
  }
  readonly property string profileLabel: profileId === "" ? "" : strings.t("profile." + profileId)

  readonly property color ink: Commons.Color.popups.text
  readonly property color cardFill: Util.alpha(ink, 0.06)
  readonly property color cardLine: Util.alpha(ink, 0.1)
  readonly property color litFill: Util.alpha(Commons.Color.accent, 0.22)

  function serviceFor(id) {
    if (!bar || !bar.shell || typeof bar.shell.firstPartyServiceFor !== "function") return null
    return bar.shell.firstPartyServiceFor(id)
  }

  function localArt(url) {
    var value = String(url || "")
    if (value.indexOf("file:///") !== 0) return ""
    if (value.indexOf("\n") !== -1 || value.indexOf("\r") !== -1) return ""
    return value
  }

  function bluetoothReadout() {
    var devices = Bluetooth.devices ? Bluetooth.devices.values : []
    var names = []
    var connected = 0
    var limit = Math.min(devices.length, 64)
    for (var i = 0; i < limit; i++) {
      var device = devices[i]
      if (!device || device.connected !== true) continue
      connected++
      if (names.length >= 6) continue
      var name = Sanitize.plain(device.deviceName || device.name || "", 40)
      if (name !== "") names.push(name)
    }
    return { connected: connected, names: names.join("  ·  ") }
  }

  function open() {
    panel.ensureContent()
    root.controller.show()
  }

  function close() {
    armedAction = ""
    root.controller.hide()
  }

  function toggle() {
    if (root.opened) root.close()
    else root.open()
  }

  function switchPanel(direction) {
    if (root.bar && typeof root.bar.switchPanelFrom === "function")
      return root.bar.switchPanelFrom(root.barIdentity, direction)
    return false
  }

  function showTab(id) {
    if (root.tabIds.indexOf(id) === -1) return
    armedAction = ""
    tab = id
  }

  function moveTab(step) {
    var index = root.tabIds.indexOf(tab)
    if (index < 0) index = 0
    var count = root.tabIds.length
    showTab(root.tabIds[(index + step + count) % count])
  }

  function moveShortcut(step) {
    var count = root.shortcutIds.length
    shortcutCursor = (shortcutCursor + step + count) % count
  }

  function refreshWeather() {
    if (!weatherProc.running) weatherProc.running = true
  }

  function refreshWifi() {
    if (!wifiProc.running) wifiProc.running = true
  }

  function applyWifi(raw) {
    var text = String(raw || "")
    if (text.length > 8000) return
    var data
    try { data = JSON.parse(text) } catch (e) { return }
    if (!data || typeof data !== "object") return
    wifiConnected = data.connected === true
    wifiSsid = Sanitize.plain(data.ssid, 64)
    var ip = Sanitize.plain(data.ip, 45)
    wifiIp = /^[0-9a-fA-F:.]+$/.test(ip) ? ip : ""
    var signal = Number(data.signal)
    wifiSignal = isFinite(signal) ? Math.max(0, Math.min(100, Math.round(signal))) : -1
    var band = String(data.band || "")
    wifiBand = (band === "2.4" || band === "5" || band === "6" || band === "60") ? band : ""
  }

  function runFixed(argv) {
    Quickshell.execDetached(argv)
  }

  function toggleWifi() {
    runFixed(["omarchy-network-wifi", wifiOn ? "off" : "on"])
    wifiRefresh.restart()
  }

  function toggleBluetooth() {
    if (!bluetoothAdapter) return
    runFixed(["omarchy-bluetooth", bluetoothOn ? "off" : "on"])
  }

  function toggleNightlight() {
    if (nightlightService && typeof nightlightService.toggle === "function") nightlightService.toggle()
  }

  function toggleDnd() {
    if (notificationService && typeof notificationService.setDoNotDisturb === "function")
      notificationService.setDoNotDisturb(!notificationService.doNotDisturb)
  }

  function toggleCaffeine() {
    if (idleService && typeof idleService.setIdleEnabled === "function")
      idleService.setIdleEnabled(!!idleService.stayAwake)
  }

  function toggleMute() {
    if (audioSink && audioSink.audio) audioSink.audio.muted = !audioSink.audio.muted
  }

  function mediaAction(action) {
    if (mediaService && typeof mediaService.runAction === "function")
      mediaService.runAction(action, false)
  }

  function cycleProfile() {
    var order = ["power-saver", "balanced", "performance"]
    var index = order.indexOf(profileId)
    var next = order[(index + 1) % order.length]
    runFixed(["omarchy-powerprofiles-set", "autodetect", next])
  }

  function reloadShownWallpaper() {
    shownWallpaper = ""
    if (!opened) return
    Qt.callLater(function() {
      if (root.opened) root.shownWallpaper = root.wallpaperPath
    })
  }

  function nextBackground() {
    runFixed(["omarchy", "theme", "bg", "next"])
    wallpaperRefresh.restart()
  }

  function chooseBackground() {
    root.close()
    runFixed(["omarchy", "theme", "bg-switcher"])
  }

  function openBuiltin(id) {
    root.close()
    if (root.bar && typeof root.bar.summonBarWidget === "function")
      root.bar.summonBarWidget(id)
  }

  function sessionAction(id) {
    if (id === "lock") {
      runFixed(["omarchy", "system", "lock"])
      root.close()
      return
    }
    if (armedAction !== id) {
      armedAction = id
      return
    }
    armedAction = ""
    if (id === "suspend") runFixed(["/usr/bin/systemctl", "suspend"])
    else if (id === "logout") runFixed(["omarchy", "system", "logout"])
    else if (id === "reboot") runFixed(["omarchy", "system", "reboot"])
    else if (id === "shutdown") runFixed(["omarchy", "system", "shutdown"])
    root.close()
  }

  function shortcutGlyph(id) {
    if (id === "wifi") return wifiOn ? Glyphs.wifi : Glyphs.wifiOff
    if (id === "bluetooth") return bluetoothOn ? Glyphs.bluetooth : Glyphs.bluetoothOff
    if (id === "nightlight") return nightlightOn ? Glyphs.night : Glyphs.sun
    if (id === "dnd") return dndOn ? Glyphs.bellOff : Glyphs.bell
    if (id === "caffeine") return Glyphs.coffee
    if (id === "audio") return outputMuted ? Glyphs.volumeOff : Glyphs.volumeHigh
    if (id === "media") return mediaPlaying ? Glyphs.pause : Glyphs.play
    if (id === "weather") return Glyphs.weather
    if (id === "wallpaper") return Glyphs.wallpaper
    if (id === "time") return Glyphs.clock
    if (id === "power") return Glyphs.power
    if (id === "session") return Glyphs.logout
    return Glyphs.viewDashboard
  }

  function shortcutLit(id) {
    if (id === "wifi") return wifiOn
    if (id === "bluetooth") return bluetoothOn
    if (id === "nightlight") return nightlightOn
    if (id === "dnd") return dndOn
    if (id === "caffeine") return caffeineOn
    if (id === "audio") return !outputMuted && outputPercent >= 0
    if (id === "media") return mediaPlaying
    return false
  }

  function shortcutLabel(id) {
    if (id === "power" && profileLabel !== "") return profileLabel
    return strings.t("shortcut." + id)
  }

  function activateShortcut(id, right) {
    if (right) {
      if (id === "wifi") { showTab("network"); return }
      if (id === "bluetooth") { showTab("bluetooth"); return }
      if (id === "audio" || id === "media") { showTab(id === "audio" ? "audio" : "media"); return }
      if (id === "weather" || id === "wallpaper" || id === "time" || id === "power" || id === "session") {
        showTab(id)
        return
      }
    }
    if (id === "wifi") toggleWifi()
    else if (id === "bluetooth") toggleBluetooth()
    else if (id === "nightlight") toggleNightlight()
    else if (id === "dnd") toggleDnd()
    else if (id === "caffeine") toggleCaffeine()
    else if (id === "audio") toggleMute()
    else if (id === "media") mediaAction("playPause")
    else if (id === "power") cycleProfile()
    else showTab(id)
  }

  function tabGlyph(id) {
    if (id === "home") return Glyphs.home
    if (id === "media") return Glyphs.music
    if (id === "weather") return Glyphs.weather
    if (id === "wallpaper") return Glyphs.wallpaper
    if (id === "time") return Glyphs.clock
    if (id === "audio") return Glyphs.volumeHigh
    if (id === "network") return Glyphs.wifi
    if (id === "bluetooth") return Glyphs.bluetooth
    if (id === "power") return Glyphs.power
    if (id === "session") return Glyphs.logout
    return Glyphs.viewDashboard
  }

  onOpenedChanged: {
    if (!opened) {
      armedAction = ""
      shownWallpaper = ""
      wifiRefresh.stop()
      wallpaperRefresh.stop()
      return
    }
    now = new Date()
    reloadShownWallpaper()
    refreshWeather()
    refreshWifi()
  }

  onWallpaperTokenChanged: reloadShownWallpaper()

  onPreloadChanged: if (preload) panel.ensureContent()
  Component.onCompleted: if (preload) panel.ensureContent()

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  // The clock runs only while the card is open.
  Timer {
    interval: 1000
    repeat: true
    running: root.opened
    triggeredOnStart: true
    onTriggered: root.now = new Date()
  }

  Timer {
    id: wifiRefresh
    interval: 900
    onTriggered: if (root.opened) root.refreshWifi()
  }

  Timer {
    id: wallpaperRefresh
    interval: 700
    onTriggered: root.wallpaperToken++
  }

  Process {
    id: weatherProc
    command: ["omarchy-weather-status"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.weatherLine = Sanitize.plain(text, 180)
    }
  }

  Process {
    id: wifiProc
    command: ["omarchy-network-wifi", "status", "--json"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyWifi(text)
    }
  }

  FileView {
    id: themeFile
    path: root.stateRoot + "/theme.name"
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.themeName = Sanitize.plain(text(), 48)
  }

  FileView {
    path: root.wallpaperPath
    watchChanges: true
    printErrors: false
    onFileChanged: root.wallpaperToken++
  }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    centerOnBar: false
    focusTarget: panel.loadedContent
    contentWidth: panel.fittedContentWidth(Style.space(700))
    contentHeight: panel.fittedContentHeight(panel.loadedContentHeight)

    content: PanelKeyCatcher {
      id: keyCatcher
      implicitWidth: Style.space(668)
      implicitHeight: Style.space(456)
      anchors.fill: parent

      onMoveRequested: function(dx, dy) {
        if (dy !== 0) root.moveTab(dy > 0 ? 1 : -1)
        else if (dx !== 0 && root.tab === "home") root.moveShortcut(dx > 0 ? 1 : -1)
      }
      onActivateRequested: {
        if (root.tab === "home") root.activateShortcut(root.shortcutIds[root.shortcutCursor], false)
      }
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }

      Row {
        anchors.fill: parent
        spacing: Style.space(12)

        Column {
          id: sidebar
          width: Style.space(52)
          height: parent.height
          spacing: Style.space(4)

          Repeater {
            model: root.tabIds

            delegate: Button {
              required property string modelData
              required property int index

              width: sidebar.width
              iconText: root.tabGlyph(modelData)
              tooltipText: strings.t("tab." + modelData)
              foreground: root.ink
              selected: root.tab === modelData
              iconSize: Style.font.iconLarge
              horizontalPadding: Style.space(8)
              verticalPadding: Style.space(6)
              onClicked: root.showTab(modelData)
            }
          }
        }

        Item {
          id: pages
          width: parent.width - sidebar.width - Style.space(12)
          height: parent.height

          Column {
            visible: root.tab === "home"
            width: parent.width
            spacing: Style.space(8)

            Row {
              width: parent.width
              spacing: Style.space(8)

              Item {
                id: wallpaperCard
                width: (parent.width - parent.spacing) / 2
                height: Style.space(128)

                Rectangle {
                  anchors.fill: parent
                  radius: Style.cornerRadius
                  color: root.cardFill
                  clip: true

                  Image {
                    anchors.fill: parent
                    source: root.shownWallpaper
                    cache: false
                    asynchronous: true
                    fillMode: Image.PreserveAspectCrop
                  }

                  Rectangle {
                    anchors.fill: parent
                    color: Qt.rgba(0, 0, 0, 0.38)
                  }

                  Column {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: Style.space(10)
                    spacing: Style.space(2)

                    PlainText {
                      width: parent.width
                      text: root.userName
                      color: "white"
                      font.pixelSize: Style.font.title
                      font.bold: true
                    }
                    PlainText {
                      width: parent.width
                      text: root.themeName
                      color: Qt.rgba(1, 1, 1, 0.82)
                      font.pixelSize: Style.font.caption
                      visible: root.themeName !== ""
                    }
                  }
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: root.showTab("wallpaper")
                }
              }

              Rectangle {
                width: (parent.width - parent.spacing) / 2
                height: Style.space(128)
                radius: Style.cornerRadius
                color: root.cardFill
                border.width: 1
                border.color: root.cardLine

                Column {
                  anchors.left: parent.left
                  anchors.right: parent.right
                  anchors.verticalCenter: parent.verticalCenter
                  anchors.leftMargin: Style.space(14)
                  anchors.rightMargin: Style.space(14)
                  spacing: Style.space(4)

                  PlainText {
                    text: root.now.toLocaleString(root.formatLocale, "HH:mm")
                    font.pixelSize: Style.space(36)
                    font.bold: true
                  }
                  PlainText {
                    width: parent.width
                    text: root.now.toLocaleDateString(root.formatLocale, strings.t("home.dateFormat"))
                    font.pixelSize: Style.font.subtitle
                  }
                  PlainText {
                    width: parent.width
                    text: root.weatherLine !== "" ? root.weatherLine : strings.t("weather.unavailable")
                    font.pixelSize: Style.font.caption
                    color: Util.alpha(root.ink, 0.75)
                  }
                }

                MouseArea {
                  anchors.fill: parent
                  cursorShape: Qt.PointingHandCursor
                  onClicked: root.showTab("weather")
                }
              }
            }

            Rectangle {
              width: parent.width
              height: Style.space(72)
              radius: Style.cornerRadius
              color: root.cardFill
              border.width: 1
              border.color: root.cardLine

              Row {
                anchors.fill: parent
                anchors.margins: Style.space(10)
                spacing: Style.space(10)

                Rectangle {
                  width: Style.space(52)
                  height: Style.space(52)
                  radius: Style.cornerRadius
                  color: Util.alpha(root.ink, 0.08)
                  clip: true

                  Image {
                    anchors.fill: parent
                    visible: root.artSource !== ""
                    source: root.artSource
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    cache: false
                  }

                  PlainText {
                    anchors.centerIn: parent
                    visible: root.artSource === ""
                    text: Glyphs.music
                    font.pixelSize: Style.font.iconLarge
                  }
                }

                Column {
                  width: Math.max(0, parent.width - Style.space(52) - Style.space(10) - Style.space(168))
                  anchors.verticalCenter: parent.verticalCenter
                  spacing: Style.space(2)

                  PlainText {
                    width: parent.width
                    text: root.hasMedia ? (root.trackTitle !== "" ? root.trackTitle : strings.t("home.unknownTrack")) : strings.t("home.nothingPlaying")
                    font.pixelSize: Style.font.subtitle
                    font.bold: true
                  }
                  PlainText {
                    width: parent.width
                    text: root.trackArtist
                    visible: root.trackArtist !== ""
                    font.pixelSize: Style.font.caption
                    color: Util.alpha(root.ink, 0.75)
                  }
                }

                Row {
                  anchors.verticalCenter: parent.verticalCenter
                  spacing: Style.space(4)

                  Button {
                    iconText: Glyphs.previous
                    tooltipText: strings.t("media.previous")
                    foreground: root.ink
                    onClicked: root.mediaAction("previous")
                  }
                  Button {
                    iconText: root.mediaPlaying ? Glyphs.pause : Glyphs.play
                    tooltipText: strings.t(root.mediaPlaying ? "media.pause" : "media.play")
                    foreground: root.ink
                    selected: root.mediaPlaying
                    onClicked: root.mediaAction("playPause")
                  }
                  Button {
                    iconText: Glyphs.next
                    tooltipText: strings.t("media.next")
                    foreground: root.ink
                    onClicked: root.mediaAction("next")
                  }
                }
              }

              MouseArea {
                anchors.fill: parent
                z: -1
                cursorShape: Qt.PointingHandCursor
                onClicked: root.showTab("media")
              }
            }

            Grid {
              id: shortcutGrid
              width: parent.width
              columns: 6
              columnSpacing: Style.space(8)
              rowSpacing: Style.space(8)

              Repeater {
                model: root.shortcutIds

                delegate: Rectangle {
                  required property string modelData
                  required property int index

                  readonly property bool lit: root.shortcutLit(modelData)
                  readonly property bool keyed: root.tab === "home" && root.shortcutCursor === index

                  width: Math.floor((shortcutGrid.width - shortcutGrid.columnSpacing * 5) / 6)
                  height: Style.space(64)
                  radius: Style.cornerRadius
                  color: lit ? root.litFill : (hover.hovered ? Util.alpha(root.ink, 0.1) : root.cardFill)
                  border.width: 1
                  border.color: keyed || lit ? Commons.Color.accent : root.cardLine

                  Column {
                    anchors.centerIn: parent
                    width: parent.width - Style.space(6)
                    spacing: Style.space(4)

                    PlainText {
                      anchors.horizontalCenter: parent.horizontalCenter
                      text: root.shortcutGlyph(modelData)
                      font.pixelSize: Style.font.iconLarge
                    }
                    PlainText {
                      width: parent.width
                      horizontalAlignment: Text.AlignHCenter
                      text: root.shortcutLabel(modelData)
                      font.pixelSize: Style.font.caption
                    }
                  }

                  HoverHandler { id: hover }

                  MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.PointingHandCursor
                    onClicked: function(mouse) {
                      root.shortcutCursor = index
                      root.activateShortcut(modelData, mouse.button === Qt.RightButton)
                    }
                  }
                }
              }
            }
          }

          Column {
            visible: root.tab !== "home"
            width: parent.width
            spacing: Style.space(12)

            PlainText {
              text: strings.t("tab." + root.tab)
              font.pixelSize: Style.font.title
              font.bold: true
            }

            Column {
              visible: root.tab === "media"
              width: parent.width
              spacing: Style.space(8)

              PlainText {
                width: parent.width
                text: root.hasMedia ? (root.trackTitle !== "" ? root.trackTitle : strings.t("home.unknownTrack")) : strings.t("home.nothingPlaying")
                font.pixelSize: Style.font.subtitle
              }
              PlainText {
                width: parent.width
                text: root.trackArtist
                visible: root.trackArtist !== ""
                color: Util.alpha(root.ink, 0.75)
              }
              Row {
                spacing: Style.space(8)
                Button { text: strings.t("media.previous"); iconText: Glyphs.previous; foreground: root.ink; bordered: true; onClicked: root.mediaAction("previous") }
                Button { text: strings.t(root.mediaPlaying ? "media.pause" : "media.play"); iconText: root.mediaPlaying ? Glyphs.pause : Glyphs.play; foreground: root.ink; bordered: true; selected: root.mediaPlaying; onClicked: root.mediaAction("playPause") }
                Button { text: strings.t("media.next"); iconText: Glyphs.next; foreground: root.ink; bordered: true; onClicked: root.mediaAction("next") }
              }
            }

            Column {
              visible: root.tab === "weather"
              width: parent.width
              spacing: Style.space(8)

              PlainText {
                width: parent.width
                wrapMode: Text.WordWrap
                elide: Text.ElideNone
                text: root.weatherLine !== "" ? root.weatherLine : strings.t("weather.unavailable")
                font.pixelSize: Style.font.subtitle
              }
              Button {
                text: strings.t("weather.open")
                iconText: Glyphs.weather
                foreground: root.ink
                bordered: true
                onClicked: root.openBuiltin("omarchy.weather")
              }
            }

            Column {
              visible: root.tab === "wallpaper"
              width: parent.width
              spacing: Style.space(8)

              Rectangle {
                width: parent.width
                height: Style.space(180)
                radius: Style.cornerRadius
                color: root.cardFill
                clip: true

                Image {
                  anchors.fill: parent
                  source: root.shownWallpaper
                  cache: false
                  asynchronous: true
                  fillMode: Image.PreserveAspectCrop
                }
              }

              PlainText {
                width: parent.width
                text: root.themeName !== "" ? root.themeName : strings.t("wallpaper.current")
              }
              Row {
                spacing: Style.space(8)
                Button { text: strings.t("wallpaper.next"); iconText: Glyphs.wallpaper; foreground: root.ink; bordered: true; onClicked: root.nextBackground() }
                Button { text: strings.t("wallpaper.choose"); iconText: Glyphs.image; foreground: root.ink; bordered: true; onClicked: root.chooseBackground() }
              }
            }

            Column {
              visible: root.tab === "time"
              width: parent.width
              spacing: Style.space(8)

              PlainText {
                text: root.now.toLocaleString(root.formatLocale, "HH:mm")
                font.pixelSize: Style.space(48)
                font.bold: true
              }
              PlainText {
                text: root.now.toLocaleDateString(root.formatLocale, strings.t("home.dateFormat"))
                font.pixelSize: Style.font.subtitle
              }
              Button {
                text: strings.t("time.open")
                iconText: Glyphs.calendar
                foreground: root.ink
                bordered: true
                onClicked: root.openBuiltin("omarchy.clock")
              }
            }

            Column {
              visible: root.tab === "audio"
              width: parent.width
              spacing: Style.space(8)

              PlainText {
                text: root.outputPercent < 0 ? strings.t("audio.muted") : (root.outputMuted ? strings.t("audio.muted") : strings.t("audio.volume").arg(Commons.I18n.formatNumber(root.outputPercent)))
                font.pixelSize: Style.font.subtitle
              }
              Row {
                spacing: Style.space(8)
                Button {
                  text: strings.t(root.outputMuted ? "audio.unmute" : "audio.mute")
                  iconText: root.outputMuted ? Glyphs.volumeOff : Glyphs.volumeHigh
                  foreground: root.ink
                  bordered: true
                  selected: root.outputMuted
                  onClicked: root.toggleMute()
                }
                Button { text: strings.t("audio.open"); iconText: Glyphs.volumeHigh; foreground: root.ink; bordered: true; onClicked: root.openBuiltin("omarchy.audio") }
              }
            }

            Column {
              visible: root.tab === "network"
              width: parent.width
              spacing: Style.space(8)

              PlainText {
                width: parent.width
                text: !root.wifiOn ? strings.t("network.off") : (root.wifiConnected && root.wifiSsid !== "" ? root.wifiSsid : strings.t("network.disconnected"))
                font.pixelSize: Style.font.subtitle
                font.bold: true
              }
              PlainText {
                width: parent.width
                visible: root.wifiOn && root.wifiSignal >= 0
                text: strings.t("network.signal").arg(Commons.I18n.formatNumber(root.wifiSignal))
              }
              PlainText {
                visible: root.wifiBand !== ""
                text: strings.t("network.band").arg(root.wifiBand)
              }
              PlainText {
                visible: root.wifiIp !== ""
                text: root.wifiIp
              }
              Row {
                spacing: Style.space(8)
                Button {
                  text: strings.t(root.wifiOn ? "network.turnOff" : "network.turnOn")
                  iconText: root.wifiOn ? Glyphs.wifi : Glyphs.wifiOff
                  foreground: root.ink
                  bordered: true
                  selected: root.wifiOn
                  onClicked: root.toggleWifi()
                }
                Button { text: strings.t("network.open"); iconText: Glyphs.wifi; foreground: root.ink; bordered: true; onClicked: root.openBuiltin("omarchy.network") }
              }
            }

            Column {
              visible: root.tab === "bluetooth"
              width: parent.width
              spacing: Style.space(8)

              PlainText {
                width: parent.width
                text: !root.bluetoothAdapter ? strings.t("bluetooth.unavailable") : (root.bluetoothOn ? strings.t("bluetooth.on") : strings.t("bluetooth.off"))
                font.pixelSize: Style.font.subtitle
                font.bold: true
              }
              PlainText {
                width: parent.width
                visible: root.bluetoothOn
                text: strings.tn("bluetooth.count", root.bluetoothSnapshot.connected).arg(Commons.I18n.formatNumber(root.bluetoothSnapshot.connected))
              }
              PlainText {
                width: parent.width
                visible: root.bluetoothSnapshot.names !== ""
                text: root.bluetoothSnapshot.names
                color: Util.alpha(root.ink, 0.75)
              }
              Row {
                spacing: Style.space(8)
                Button {
                  enabled: !!root.bluetoothAdapter
                  text: strings.t(root.bluetoothOn ? "bluetooth.turnOff" : "bluetooth.turnOn")
                  iconText: root.bluetoothOn ? Glyphs.bluetooth : Glyphs.bluetoothOff
                  foreground: root.ink
                  bordered: true
                  selected: root.bluetoothOn
                  onClicked: root.toggleBluetooth()
                }
                Button { text: strings.t("bluetooth.open"); iconText: Glyphs.bluetooth; foreground: root.ink; bordered: true; onClicked: root.openBuiltin("omarchy.bluetooth") }
              }
            }

            Column {
              visible: root.tab === "power"
              width: parent.width
              spacing: Style.space(8)

              PlainText {
                text: root.batteryPercent < 0 ? strings.t("power.noBattery") : strings.t("power.percent").arg(Commons.I18n.formatNumber(root.batteryPercent))
                font.pixelSize: Style.font.subtitle
                font.bold: true
              }
              PlainText {
                text: root.batteryPercent < 0 ? "" : (root.onBattery ? strings.t("power.onBattery") : strings.t("power.pluggedIn"))
                visible: root.batteryPercent >= 0
              }
              PlainText {
                text: root.profileLabel
                visible: root.profileLabel !== ""
              }
              Row {
                spacing: Style.space(8)
                Button { text: strings.t("power.cycle"); iconText: Glyphs.power; foreground: root.ink; bordered: true; onClicked: root.cycleProfile() }
                Button { text: strings.t("power.open"); iconText: Glyphs.power; foreground: root.ink; bordered: true; onClicked: root.openBuiltin("omarchy.power") }
              }
            }

            Column {
              visible: root.tab === "session"
              width: parent.width
              spacing: Style.space(8)

              Flow {
                width: parent.width
                spacing: Style.space(8)

                Button { text: strings.t("session.lock"); iconText: Glyphs.lock; foreground: root.ink; bordered: true; onClicked: root.sessionAction("lock") }
                Button {
                  text: strings.t(root.armedAction === "suspend" ? "session.confirmSuspend" : "session.suspend")
                  iconText: Glyphs.sleep
                  foreground: root.ink
                  bordered: true
                  selected: root.armedAction === "suspend"
                  onClicked: root.sessionAction("suspend")
                }
                Button {
                  text: strings.t(root.armedAction === "logout" ? "session.confirmLogout" : "session.logout")
                  iconText: Glyphs.logout
                  foreground: root.ink
                  bordered: true
                  selected: root.armedAction === "logout"
                  onClicked: root.sessionAction("logout")
                }
                Button {
                  text: strings.t(root.armedAction === "reboot" ? "session.confirmReboot" : "session.reboot")
                  iconText: Glyphs.restart
                  foreground: root.ink
                  bordered: true
                  selected: root.armedAction === "reboot"
                  onClicked: root.sessionAction("reboot")
                }
                Button {
                  text: strings.t(root.armedAction === "shutdown" ? "session.confirmShutdown" : "session.shutdown")
                  iconText: Glyphs.power
                  foreground: root.ink
                  bordered: true
                  selected: root.armedAction === "shutdown"
                  onClicked: root.sessionAction("shutdown")
                }
              }
            }
          }
        }
      }
    }
  }
}
