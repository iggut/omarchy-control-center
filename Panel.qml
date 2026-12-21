import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Services.UPower
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Glyphs.js" as Glyphs
import "Sanitize.js" as Sanitize
import "Calendar.js" as Calendar
import "Stats.js" as Stats
import "Tabs.js" as Tabs
import "Weather.js" as Weather
import "components"
import "pages"

// Noctalia's control center, in Omarchy's theme: a sidebar of jobs and a
// page for each, built on Omarchy's shell services, panels, and commands.
// Deep flows (Wi-Fi passphrases, Bluetooth pairing, display arrangement)
// stay in Omarchy's own panels; this one drives them.
Panel {
  id: root
  moduleName: "iggut.control-center"
  ipcTarget: "iggut.control-center"
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null
  property bool preload: false
  readonly property var barIdentity: hostWidget || root

  // ---- navigation ------------------------------------------------------
  property string tab: "home"
  property int shortcutCursor: 0
  property string armedAction: ""
  property int wifiCursor: -1
  property int bluetoothCursor: -1

  readonly property var allTabIds: ["home", "media", "audio", "monitor", "network", "bluetooth", "weather", "time", "notifications", "power", "wallpaper", "system", "session"]
  readonly property var hiddenTabs: {
    var value = setting("hiddenTabs", [])
    return Array.isArray(value) ? value.map(function(entry) { return String(entry) }) : []
  }
  // Order the user dragged into place, then any shell.json tabOrder seed, then
  // the default order for tabs neither mentions.
  property var savedTabOrder: []
  readonly property var tabIds: {
    var hidden = hiddenTabs
    var allowed = allTabIds.filter(function(id) { return hidden.indexOf(id) === -1 })
    var preferred = savedTabOrder.length > 0 ? savedTabOrder : setting("tabOrder", [])
    var ordered = Tabs.normalizeOrder(preferred, allowed)
    return ordered.length > 0 ? ordered : ["home"]
  }
  onTabIdsChanged: {
    if (tabIds.indexOf(tab) === -1) tab = tabIds[0]
    if (draggingTab && tabIds.indexOf(dragTabId) === -1) cancelTabDrag()
  }

  readonly property var defaultShortcutIds: ["wifi", "bluetooth", "nightlight", "dnd", "caffeine", "audio", "media", "weather", "wallpaper", "time", "power", "session"]
  readonly property var shortcutIds: {
    var configured = setting("shortcuts", null)
    if (!Array.isArray(configured) || configured.length === 0) return defaultShortcutIds
    var out = []
    for (var i = 0; i < configured.length && out.length < 12; i++) {
      var id = String(configured[i])
      if (defaultShortcutIds.indexOf(id) !== -1 && out.indexOf(id) === -1) out.push(id)
    }
    return out.length > 0 ? out : defaultShortcutIds
  }
  onShortcutIdsChanged: if (shortcutCursor >= shortcutIds.length) shortcutCursor = 0
  readonly property bool showShortcutLabels: setting("showShortcutLabels", true) !== false

  // Layout preferences, all optional in shell.json.
  readonly property int configuredWidth: {
    var n = parseInt(String(setting("width", 700)), 10)
    if (!isFinite(n)) n = 700
    return Math.max(600, Math.min(1000, n))
  }
  readonly property string sidebarStyle: {
    var value = String(setting("sidebar", "compact"))
    return value === "full" || value === "none" ? value : "compact"
  }
  readonly property int sidebarWidth: sidebarStyle === "none" ? 0 : sidebarStyle === "full" ? Style.space(156) : Style.space(56)

  // ---- clock and identity ---------------------------------------------
  property date now: new Date()
  readonly property var formatLocale: Qt.locale(Commons.I18n.formatLocale)
  readonly property string todayKey: Calendar.keyForDate(now)
  readonly property int currentWeek: Calendar.isoWeek(now.getFullYear(), now.getMonth(), now.getDate())

  readonly property string home: Quickshell.env("HOME") || ""
  readonly property string stateBase: {
    var stateHome = Quickshell.env("XDG_STATE_HOME")
    if (!stateHome) stateHome = home + "/.local/state"
    return stateHome + "/omarchy"
  }
  readonly property string stateRoot: stateBase + "/current"
  readonly property string controlStateDir: stateBase + "/control-center"
  readonly property string tabOrderPath: controlStateDir + "/tab-order.json"
  readonly property string wallpaperPath: stateRoot + "/background"
  readonly property string userName: Sanitize.plain(Quickshell.env("USER") || "", 32)
  readonly property string userInitial: userName !== "" ? userName.charAt(0).toUpperCase() : "?"
  property string hostName: ""

  readonly property string avatarPath: {
    var custom = setting("avatar", "")
    if (typeof custom === "string" && custom.charAt(0) === "/" && custom.indexOf("\n") === -1 && custom.indexOf("\r") === -1)
      return custom
    return home + "/.face"
  }
  property bool avatarExists: false
  readonly property string avatarSource: avatarExists ? "file://" + avatarPath : ""

  // ---- media -----------------------------------------------------------
  // Mpris comes straight from Quickshell. The first-party service proxies are
  // only handed to full-bar plugins, not to third-party bar widgets.
  readonly property var mediaPlayers: Mpris.players ? Mpris.players.values : []
  property string preferredPlayerKey: ""
  readonly property var activePlayer: {
    var list = mediaPlayers
    var preferred = preferredPlayerKey
    for (var i = 0; i < list.length; i++)
      if (preferred !== "" && playerKey(list[i]) === preferred) return list[i]
    for (var p = 0; p < list.length; p++)
      if (list[p] && list[p].isPlaying) return list[p]
    for (var m = 0; m < list.length; m++)
      if (list[m] && (String(list[m].trackTitle || "") !== "" || String(list[m].trackArtist || "") !== "")) return list[m]
    return list.length > 0 ? list[0] : null
  }
  readonly property bool hasMedia: !!(activePlayer && (String(activePlayer.trackTitle || "") !== "" || String(activePlayer.trackArtist || "") !== "" || activePlayer.isPlaying))
  readonly property bool mediaPlaying: !!(activePlayer && activePlayer.isPlaying)
  readonly property string trackTitle: Sanitize.plain(activePlayer ? (activePlayer.trackTitle || "") : "", 80)
  readonly property string trackArtist: Sanitize.plain(activePlayer ? (activePlayer.trackArtist || "") : "", 80)
  readonly property string trackAlbum: Sanitize.plain(activePlayer ? (activePlayer.trackAlbum || "") : "", 80)
  readonly property string artSource: localArt(activePlayer ? activePlayer.trackArtUrl : "")
  readonly property string activePlayerLabel: activePlayer ? playerLabel(activePlayer) : ""
  readonly property var playerRows: {
    var out = []
    var list = mediaPlayers
    for (var i = 0; i < list.length && out.length < 8; i++) {
      var player = list[i]
      if (!player) continue
      var key = playerKey(player)
      if (key === "") continue
      out.push({
        key: key,
        label: playerLabel(player),
        playing: !!player.isPlaying,
        active: player === activePlayer
      })
    }
    return out
  }

  function playerKey(player) {
    if (!player) return ""
    return Sanitize.plain(player.dbusName || player.identity || "", 80)
  }

  function playerLabel(player) {
    if (!player) return ""
    var label = Sanitize.plain(player.identity || player.desktopEntry || "", 40)
    return label !== "" ? label : t("media.player")
  }

  function selectMediaPlayer(key) {
    preferredPlayerKey = String(key || "")
  }

  function mediaAvailable(action) {
    var player = activePlayer
    if (!player) return false
    if (action === "previous") return !!player.canGoPrevious
    if (action === "next") return !!player.canGoNext
    return action === "playPause" && !!(player.canTogglePlaying || (player.isPlaying ? player.canPause : player.canPlay))
  }

  function mediaAction(action) {
    if (!mediaAvailable(action)) return
    var player = activePlayer
    if (!player) return
    if (action === "next") {
      if (player.canGoNext) player.next()
    } else if (action === "previous") {
      if (player.canGoPrevious) player.previous()
    } else if (action === "playPause") {
      if (player.isPlaying && player.canPause) player.pause()
      else if (!player.isPlaying && player.canPlay) player.play()
      else if (player.canTogglePlaying) player.togglePlaying()
    }
  }

  function localArt(url) {
    var value = String(url || "")
    if (value.indexOf("file:///") !== 0) return ""
    if (value.indexOf("\n") !== -1 || value.indexOf("\r") !== -1) return ""
    return value
  }

  // ---- audio -----------------------------------------------------------
  readonly property var audioSink: Pipewire.defaultAudioSink
  readonly property var audioSource: Pipewire.defaultAudioSource
  readonly property var pipewireNodes: Pipewire.nodes ? Pipewire.nodes.values : []
  readonly property bool outputMuted: !!(audioSink && audioSink.audio && audioSink.audio.muted)
  readonly property int outputPercent: audioSink && audioSink.audio ? Math.round(Math.max(0, Number(audioSink.audio.volume) || 0) * 100) : -1
  readonly property bool inputMuted: !!(audioSource && audioSource.audio && audioSource.audio.muted)
  readonly property int inputPercent: audioSource && audioSource.audio ? Math.round(Math.max(0, Number(audioSource.audio.volume) || 0) * 100) : -1
  readonly property var sinkRows: nodeRows(true)
  readonly property var sourceRows: nodeRows(false)

  function nodeRows(wantSink) {
    var out = []
    var nodes = pipewireNodes
    var current = wantSink ? audioSink : audioSource
    for (var i = 0; i < nodes.length && out.length < 24; i++) {
      var node = nodes[i]
      if (!node || node.isStream) continue
      if (wantSink ? !node.isSink : node.isSink) continue
      if (!wantSink && !node.audio) continue
      var name = String(node.name || "")
      if (name === "quickshell") continue
      var label = Sanitize.plain(node.description || node.nickname || name, 64)
      if (label === "") label = Sanitize.plain(name, 64)
      out.push({ id: node.id, name: name, label: label, active: !!(current && node.id === current.id) })
    }
    return out
  }

  function resolveNode(row) {
    if (!row) return null
    var nodes = pipewireNodes
    for (var i = 0; i < nodes.length; i++) {
      var node = nodes[i]
      if (node && node.id === row.id && String(node.name || "") === row.name) return node
    }
    return null
  }

  function setDefaultSink(row) {
    var node = resolveNode(row)
    if (!node) return
    Pipewire.preferredDefaultAudioSink = node
    runFixed(["omarchy-audio-output-set-default", String(node.id), String(node.name)])
  }

  function setDefaultSource(row) {
    var node = resolveNode(row)
    if (!node) return
    if (node.audio) Pipewire.preferredDefaultAudioSource = node
    runFixed(["omarchy-audio-input-set-default", String(node.id), String(node.name)])
  }

  function setOutputVolume(value) {
    if (!audioSink || !audioSink.audio) return
    audioSink.audio.volume = Math.max(0, Math.min(1, Number(value) || 0))
  }

  function setInputVolume(value) {
    if (!audioSource || !audioSource.audio) return
    audioSource.audio.volume = Math.max(0, Math.min(1, Number(value) || 0))
  }

  function nudgeOutputVolume(delta) {
    var base = outputPercent < 0 ? 0.5 : outputPercent / 100
    setOutputVolume(base + delta)
  }

  function toggleMute() {
    if (audioSink && audioSink.audio) audioSink.audio.muted = !audioSink.audio.muted
  }

  function toggleInputMute() {
    if (audioSource && audioSource.audio) audioSource.audio.muted = !audioSource.audio.muted
  }

  // ---- wi-fi -----------------------------------------------------------
  readonly property bool wifiOn: Networking.wifiEnabled === true
  readonly property var wiredDevice: {
    var devices = Networking.devices ? Networking.devices.values : []
    for (var i = 0; i < devices.length; i++) {
      var device = devices[i]
      if (device && device.type === DeviceType.Wired && device.connected) return device
    }
    return null
  }
  readonly property bool wiredConnected: wiredDevice !== null
  readonly property var wifiDevice: {
    var devices = Networking.devices ? Networking.devices.values : []
    for (var i = 0; i < devices.length; i++) {
      var device = devices[i]
      if (device && device.type === DeviceType.Wifi) return device
    }
    return null
  }
  readonly property var wifiNetworkObjects: wifiDevice && wifiDevice.networks ? wifiDevice.networks.values : []
  property int wifiTick: 0
  readonly property var wifiRows: {
    var tick = wifiTick
    var networks = wifiNetworkObjects
    var rows = []
    for (var i = 0; i < networks.length && rows.length < 64; i++) {
      var network = networks[i]
      if (!network) continue
      var raw = String(network.name || "")
      var signal = Math.round(Math.max(0, Math.min(1, Number(network.signalStrength) || 0)) * 100)
      rows.push({
        raw: raw,
        ssid: Sanitize.plain(raw, 64),
        connected: !!network.connected,
        known: !!network.known,
        signal: signal
      })
    }
    rows.sort(function(a, b) {
      if (a.connected !== b.connected) return a.connected ? -1 : 1
      if (a.known !== b.known) return a.known ? -1 : 1
      return b.signal - a.signal
    })
    return rows
  }

  property bool wifiConnected: false
  property string wifiSsid: ""
  property string wifiIp: ""
  property int wifiSignal: -1
  property string wifiBand: ""

  function wifiGlyph(strength) {
    if (!wifiOn) return Glyphs.wifiOff
    var value = Number(strength)
    if (!isFinite(value) || value < 0) return Glyphs.wifi
    if (value >= 60) return Glyphs.wifi4
    if (value >= 50) return Glyphs.wifi3
    if (value >= 40) return Glyphs.wifi2
    if (value >= 15) return Glyphs.wifi1
    return Glyphs.wifi0
  }

  // Same choice Omarchy's network widget makes: wired first, then Wi-Fi
  // strength, and the disconnected outline when nothing is up.
  function networkGlyph() {
    if (wiredConnected) return Glyphs.ethernet
    if (!wifiOn || !wifiConnected) return Glyphs.wifiOff
    return wifiGlyph(wifiSignal)
  }

  function refreshWifi() {
    if (!wifiProc.running) wifiProc.running = true
  }

  // Only the fields the panel draws leave this parser. The status JSON also
  // carries the MAC, gateway, UUID and DNS; none of them are read.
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
    var signal = data.signal
    wifiSignal = typeof signal === "number" && isFinite(signal) ? Math.max(0, Math.min(100, Math.round(signal))) : -1
    var band = String(data.band || "")
    wifiBand = (band === "2.4" || band === "5" || band === "6" || band === "60") ? band : ""
  }

  function toggleWifi() {
    runFixed(["omarchy-network-wifi", wifiOn ? "off" : "on"])
    wifiRefresh.restart()
  }

  function wifiNetworkForSsid(ssid) {
    var networks = wifiNetworkObjects
    for (var i = 0; i < networks.length; i++)
      if (networks[i] && String(networks[i].name || "") === String(ssid || "")) return networks[i]
    return null
  }

  function needsWifiCredentials(security) {
    return security !== WifiSecurityType.Open && security !== WifiSecurityType.Owe
  }

  function connectWifi(ssid) {
    if (String(ssid || "") === "") return
    var command = ["omarchy-network-wifi", "connect"]
    if (wifiDevice && wifiDevice.name) {
      command.push("--interface")
      command.push(String(wifiDevice.name))
    }
    command.push("--")
    command.push(String(ssid || ""))
    runFixed(command)
  }

  function disconnectWifi() {
    var command = ["omarchy-network-wifi", "disconnect"]
    if (wifiDevice && wifiDevice.name) {
      command.push("--")
      command.push(String(wifiDevice.name))
    }
    runFixed(command)
  }

  function wifiRowAction(row) {
    if (!row) return
    if (!wifiOn) { toggleWifi(); return }
    if (row.raw === "") { openBuiltin("omarchy.network"); return }
    if (row.connected) { disconnectWifi(); return }
    var network = wifiNetworkForSsid(row.raw)
    if (!network) return
    if (needsWifiCredentials(network.security) && !network.known) {
      openBuiltin("omarchy.network")
      return
    }
    connectWifi(network.name || row.raw)
  }

  // ---- bluetooth -------------------------------------------------------
  readonly property var bluetoothAdapter: Bluetooth.defaultAdapter
  readonly property bool bluetoothOn: !!(bluetoothAdapter && bluetoothAdapter.enabled)
  readonly property var bluetoothDevices: Bluetooth.devices ? Bluetooth.devices.values : []
  readonly property var bluetoothGroups: groupBluetooth(bluetoothDevices)
  readonly property var bluetoothFlatRows: bluetoothGroups.connected.concat(bluetoothGroups.known).concat(bluetoothGroups.discovered)

  property var pendingBluetooth: ({})

  function groupBluetooth(devices) {
    var connected = []
    var known = []
    var discovered = []
    for (var i = 0; i < devices.length && i < 64; i++) {
      var device = devices[i]
      if (!device) continue
      var label = Sanitize.plain(device.deviceName || device.name || "", 40)
      if (label === "") continue
      var address = Sanitize.plain(device.address || "", 32)
      if (address === "") continue
      var row = {
        address: address,
        label: label,
        connected: !!device.connected,
        known: !!(device.paired || device.bonded || device.trusted),
        batteryAvailable: !!device.batteryAvailable,
        battery: Number(device.battery) || 0
      }
      if (row.connected) connected.push(row)
      else if (row.known) known.push(row)
      else discovered.push(row)
    }
    function byLabel(a, b) { return a.label.localeCompare(b.label) }
    connected.sort(byLabel)
    known.sort(byLabel)
    discovered.sort(byLabel)
    return { connected: connected, known: known, discovered: discovered }
  }

  function pendingBluetoothLabel(address) {
    var action = pendingBluetooth[address]
    if (action === "connecting") return t("bluetooth.connecting")
    if (action === "disconnecting") return t("bluetooth.disconnecting")
    return ""
  }

  function setBluetoothPending(address, action) {
    var next = {}
    for (var key in pendingBluetooth) next[key] = pendingBluetooth[key]
    if (action) next[address] = action
    else delete next[address]
    pendingBluetooth = next
    if (action) bluetoothPendingTimer.restart()
  }

  function clearBluetoothPending() { pendingBluetooth = ({}) }

  function toggleBluetooth() {
    if (!bluetoothAdapter) return
    runFixed(["omarchy-bluetooth", bluetoothOn ? "off" : "on"])
  }

  function toggleBluetoothScan() {
    if (!bluetoothAdapter || !bluetoothOn) return
    bluetoothAdapter.discovering = !bluetoothAdapter.discovering
  }

  function bluetoothRowAction(row) {
    if (!row || pendingBluetooth[row.address]) return
    if (row.connected) {
      runFixed(["omarchy-bluetooth", "disconnect", "--", row.address])
      setBluetoothPending(row.address, "disconnecting")
      return
    }
    if (row.known) {
      runFixed(["omarchy-bluetooth", "connect", "--", row.address])
      setBluetoothPending(row.address, "connecting")
      return
    }
    openBuiltin("omarchy.bluetooth")
  }

  // ---- quick toggles ---------------------------------------------------
  // These live in Omarchy's own services and files. Third-party bar widgets
  // do not get the first-party service proxies, so drive the same CLIs the
  // Omarchy menu and bar indicators use.
  property bool nightlightOn: false
  property bool dndOn: false
  property bool caffeineOn: false

  function applyNightlightStatus(raw) {
    var text = String(raw || "")
    if (text.length > 2000) return
    var data
    try { data = JSON.parse(text) } catch (e) { return }
    if (data && typeof data === "object") nightlightOn = data.enabled === true
  }

  function applyDndStatus(raw) {
    dndOn = String(raw || "").trim() === "on"
  }

  function applyCaffeineStatus(raw) {
    var text = String(raw || "")
    if (text.length > 2000) return
    var data
    try { data = JSON.parse(text) } catch (e) { return }
    if (data && typeof data === "object") caffeineOn = data.enabled === true
  }

  function refreshNightlight() { if (!nightlightStatusProc.running) nightlightStatusProc.running = true }
  function refreshDnd() { if (!dndStatusProc.running) dndStatusProc.running = true }
  function refreshCaffeine() { if (!idleStatusProc.running) idleStatusProc.running = true }

  function refreshToggleStates() {
    refreshNightlight()
    refreshDnd()
    refreshCaffeine()
  }

  function toggleNightlight() {
    runFixed(["omarchy-toggle-nightlight"])
    nightlightRefresh.restart()
  }

  function toggleDnd() {
    runFixed(["omarchy-shell", "notifications", "toggleDnd"])
    dndRefresh.restart()
  }

  function toggleCaffeine() {
    runFixed(["omarchy-toggle-idle"])
    caffeineRefresh.restart()
  }

  // ---- notifications ---------------------------------------------------
  readonly property int notificationStamp: Math.floor(now.getTime() / 1000)
  readonly property string notificationHistoryPath: home + "/.local/state/omarchy/notifications/history.json"
  property var notificationHistory: []
  readonly property var notificationRows: notificationHistory

  // The notification service keeps its history in this file and does not
  // expose it to plugins, so read the same JSON it writes. Every field is
  // untrusted and is capped before it reaches a page.
  function applyNotificationHistory(raw) {
    var text = String(raw || "")
    if (text.length > 262144) { notificationHistory = []; return }
    var list
    try { list = JSON.parse(text) } catch (e) { notificationHistory = []; return }
    if (!Array.isArray(list)) { notificationHistory = []; return }
    var rows = []
    for (var i = 0; i < list.length && rows.length < 20; i++) {
      var entry = list[i]
      if (!entry || typeof entry !== "object") continue
      rows.push({
        app: Sanitize.plain(entry.app, 40),
        summary: Sanitize.plain(entry.summary, 120),
        body: Sanitize.plain(entry.body, 240),
        ts: Number(entry.ts) || 0,
        urgency: Number(entry.urgency) || 1
      })
    }
    notificationHistory = rows
  }

  function relativeTime(stamp) {
    var seconds = Math.max(0, notificationStamp - Math.floor(Number(stamp) || 0))
    if (seconds < 60) return t("time.justNow")
    if (seconds < 3600) {
      var minutes = Math.floor(seconds / 60)
      return tn("time.minutesAgo", minutes).arg(Commons.I18n.formatNumber(minutes))
    }
    if (seconds < 86400) {
      var hours = Math.floor(seconds / 3600)
      return tn("time.hoursAgo", hours).arg(Commons.I18n.formatNumber(hours))
    }
    var days = Math.floor(seconds / 86400)
    return tn("time.daysAgo", days).arg(Commons.I18n.formatNumber(days))
  }

  function replayNotifications() {
    runFixed(["omarchy-shell", "notifications", "showHistory"])
  }

  function dismissNotifications() {
    runFixed(["omarchy-shell", "notifications", "dismissAll"])
  }

  function sendTestNotification() {
    runFixed(["omarchy-notification-send", "--app-name", "Control Center", "-g", Glyphs.bell, t("notifications.testTitle"), t("notifications.testBody")])
  }

  // ---- power -----------------------------------------------------------
  readonly property var batteryDevice: UPower.displayDevice
  readonly property bool batteryPresent: !!(batteryDevice && batteryDevice.isPresent)
  property var batteryInfo: ({})
  readonly property bool batteryLimitSupported: batteryInfo.limit_supported === "1"
  readonly property bool batteryLimitOn: batteryInfo.limit_state === "on" || batteryInfo.limit_state === "once"
  readonly property string batteryHealthText: Sanitize.plain(batteryInfo.health || "", 12)
  readonly property string batteryCyclesText: Sanitize.plain(batteryInfo.cycles || "", 12)
  readonly property string batteryThresholdText: Sanitize.plain(batteryInfo.threshold || "", 16)
  readonly property int batteryPercent: {
    if (!batteryPresent) return -1
    return Math.round(Math.max(0, Math.min(1, Number(batteryDevice.percentage) || 0)) * 100)
  }
  readonly property bool onBattery: UPower.onBattery === true
  readonly property string profileId: {
    // The battery service proxy does not carry the active profile, so ask
    // power-profiles-daemon through UPower's binding directly.
    if (PowerProfiles.profile === PowerProfile.PowerSaver) return "power-saver"
    if (PowerProfiles.profile === PowerProfile.Performance) return "performance"
    return "balanced"
  }
  readonly property string profileLabel: profileId === "" ? "" : t("profile." + profileId)
  readonly property var profileOptions: [
    { id: "power-saver", label: t("profile.power-saver") },
    { id: "balanced", label: t("profile.balanced") },
    { id: "performance", label: t("profile.performance") }
  ]

  function batteryGlyph() {
    if (!batteryPresent) return Glyphs.plug
    var charged = batteryDevice.state === UPowerDeviceState.FullyCharged
    return Glyphs.batteryGlyph(batteryPercent, !onBattery, charged)
  }

  readonly property string batteryStateLabel: {
    if (!batteryPresent) return t("power.noBattery")
    if (batteryDevice.state === UPowerDeviceState.Charging) return t("power.charging")
    if (onBattery) return t("power.onBattery")
    return t("power.pluggedIn")
  }

  readonly property string batteryTimeLabel: {
    if (!batteryPresent) return ""
    if (onBattery && batteryDevice.timeToEmpty > 0)
      return t("power.remaining").arg(Stats.formatUptime(batteryDevice.timeToEmpty))
    if (batteryDevice.timeToFull > 0)
      return t("power.untilFull").arg(Stats.formatUptime(batteryDevice.timeToFull))
    return ""
  }

  function setProfile(id) {
    if (id !== "power-saver" && id !== "balanced" && id !== "performance") return
    runFixed(["omarchy-powerprofiles-set", "autodetect", id])
  }

  function refreshBatteryInfo() {
    if (opened && batteryPresent && !batteryInfoProc.running) batteryInfoProc.running = true
  }

  function toggleBatteryLimit() {
    runFixed(["omarchy-battery-limit", batteryLimitOn ? "off" : "on"])
    batteryInfoRefresh.restart()
  }

  function cycleProfile() {
    var order = ["power-saver", "balanced", "performance"]
    var index = order.indexOf(profileId)
    setProfile(index < 0 ? "balanced" : order[(index + 1) % order.length])
  }

  // ---- brightness ------------------------------------------------------
  property bool brightnessAvailable: false
  property int brightnessPercent: 0
  property string focusedMonitor: ""
  property int pendingBrightness: -1
  readonly property string safeMonitor: /^[A-Za-z0-9._:-]+$/.test(focusedMonitor) ? focusedMonitor : ""

  function sanitizeMonitor(value) {
    var text = String(value || "").replace(/^\s+|\s+$/g, "")
    if (!/^[A-Za-z0-9._:-]+$/.test(text)) return ""
    return text.slice(0, 32)
  }

  function refreshBrightness() {
    if (!monitorStateProc.running) monitorStateProc.running = true
  }

  function applyMonitorState(raw) {
    var lines = String(raw || "").split("\n")
    focusedMonitor = sanitizeMonitor(lines[5])
    var level = String(lines[0] || "").replace(/^\s+|\s+$/g, "")
    var value = parseInt(level, 10)
    if (level === "" || level === "unavailable" || !isFinite(value)) {
      brightnessAvailable = false
      return
    }
    brightnessAvailable = true
    brightnessPercent = Math.max(0, Math.min(100, value))
  }

  function previewBrightness(value) {
    brightnessPercent = Math.max(1, Math.min(100, Math.round(Number(value) || 1)))
    brightnessDebounce.restart()
  }

  function commitBrightness(value) {
    brightnessPercent = Math.max(1, Math.min(100, Math.round(Number(value) || 1)))
    brightnessDebounce.stop()
    setBrightnessNow(brightnessPercent)
  }

  function setBrightnessNow(percent) {
    if (safeMonitor === "") return
    if (brightnessSetProc.running) {
      pendingBrightness = percent
      return
    }
    brightnessSetProc.command = ["omarchy-brightness-display", "--no-osd", "--monitor", safeMonitor, String(percent) + "%"]
    brightnessSetProc.running = true
  }

  // ---- system ----------------------------------------------------------
  property string osName: ""
  property string kernelVersion: ""
  property string cpuModel: ""
  property int memPercent: 0
  property string memUsedText: ""
  property string memTotalText: ""
  property real loadAvg: 0
  property real uptimeSeconds: 0
  property real cpuPercent: -1
  property var cpuHistory: []
  property var cpuSample: null
  property var netSample: null
  property real netRxRate: 0
  property real netTxRate: 0
  property var netHistory: []
  property real netPeak: 1024

  readonly property string memoryText: memTotalText === "" ? "" : memUsedText + " / " + memTotalText
  readonly property string uptimeText: Stats.formatUptime(uptimeSeconds)
  readonly property string loadText: Commons.I18n.formatNumber(loadAvg, 2)

  function applyMeminfo(raw) {
    var info = Stats.parseMeminfo(raw)
    memPercent = info.percent
    memUsedText = Stats.formatBytes(info.usedBytes)
    memTotalText = Stats.formatBytes(info.totalBytes)
  }

  function applyCpuStat(raw) {
    var next = Stats.parseCpuSample(raw)
    if (!next) return
    var percent = Stats.cpuPercent(cpuSample, next)
    cpuSample = next
    if (percent < 0) return
    cpuPercent = percent
    var history = cpuHistory.slice()
    history.push(percent)
    while (history.length > 40) history.shift()
    cpuHistory = history
  }

  function applyNetDev(raw) {
    var next = Stats.parseNetDev(raw)
    var at = Date.now()
    if (netSample && netSample.at > 0) {
      var rates = Stats.netRates(netSample, next, (at - netSample.at) / 1000)
      netRxRate = rates.rx
      netTxRate = rates.tx
      var total = rates.rx + rates.tx
      var history = netHistory.slice()
      history.push(total)
      while (history.length > 40) history.shift()
      netHistory = history
      if (total > netPeak) netPeak = total
    }
    netSample = { rxBytes: next.rxBytes, txBytes: next.txBytes, at: at }
  }

  function formatRate(value) {
    return Stats.formatBytes(Math.max(0, Number(value) || 0)) + "/s"
  }

  function refreshSystem() {
    memFile.reload()
    loadFile.reload()
    uptimeFile.reload()
    statFile.reload()
    netFile.reload()
  }

  // ---- weather ---------------------------------------------------------
  property string weatherLine: ""
  property string weatherGlyph: Glyphs.weather
  readonly property bool weatherLoading: weatherProc.running || weatherIconProc.running || weatherForecastProc.running || weatherOpenMeteoProc.running
  property var weatherLocation: ({ name: "", latitude: null, longitude: null, country: "" })
  property var weatherReport: ({})
  property var weatherOpenMeteoDays: []
  readonly property string weatherLocationPath: home + "/.local/state/omarchy/settings/weather.json"

  readonly property bool weatherHasData: !!(weatherReport && weatherReport.current && weatherReport.current.tempC !== undefined)
  readonly property var weatherCurrent: weatherHasData ? weatherReport.current : ({})
  readonly property var weatherToday: weatherReport && weatherReport.today ? weatherReport.today : ({})
  readonly property var weatherHourly: weatherReport && Array.isArray(weatherReport.hourly) ? weatherReport.hourly : []
  readonly property var weatherDays: {
    if (Array.isArray(weatherOpenMeteoDays) && weatherOpenMeteoDays.length > 0) return weatherOpenMeteoDays.slice(0, 5)
    if (weatherReport && Array.isArray(weatherReport.days)) return weatherReport.days.slice(0, 5)
    return []
  }
  readonly property string weatherPlace: {
    var report = weatherReport || {}
    var parts = []
    if (report.place) parts.push(String(report.place))
    if (report.country) parts.push(String(report.country))
    if (parts.length === 0 && weatherLocation && weatherLocation.name) parts.push(String(weatherLocation.name))
    return parts.join(", ")
  }
  readonly property string weatherUpdated: weatherReport && weatherReport.updated ? String(weatherReport.updated) : ""
  readonly property string weatherCountry: {
    var loc = weatherLocation || {}
    if (loc.country) return String(loc.country)
    return weatherReport && weatherReport.country ? String(weatherReport.country) : ""
  }
  readonly property bool weatherImperial: Weather.shouldUseImperial(
    "",
    Weather.measurementLocale(Quickshell.env("LC_ALL"), Quickshell.env("LC_MEASUREMENT"), Quickshell.env("LANG") || Qt.locale().name),
    weatherCountry)

  readonly property string weatherQuery: {
    var loc = weatherLocation || {}
    var lat = loc.latitude === null || loc.latitude === undefined ? NaN : Number(loc.latitude)
    var lon = loc.longitude === null || loc.longitude === undefined ? NaN : Number(loc.longitude)
    if (isFinite(lat) && isFinite(lon) && Math.abs(lat) <= 90 && Math.abs(lon) <= 180)
      return String(lat) + "," + String(lon)
    var name = String(loc.name || "").replace(/[^\w\s.,'’()-]/g, "").replace(/\s+/g, " ").replace(/^\s+|\s+$/g, "").slice(0, 80)
    return name === "" ? "" : encodeURIComponent(name)
  }
  readonly property string weatherForecastUrl: "https://wttr.in/" + weatherQuery + "?format=j1"

  function refreshWeather() {
    if (!weatherProc.running) weatherProc.running = true
    if (!weatherIconProc.running) weatherIconProc.running = true
    if (!weatherForecastProc.running) weatherForecastProc.running = true
  }

  function applyWeatherGlyph(raw) {
    var text = Sanitize.plain(raw, 8).trim()
    if (text === "") return
    var ch = text.charAt(0)
    var code = ch.charCodeAt(0)
    if (code < 0xE000 || code > 0xF8FF) return
    weatherGlyph = ch
  }

  function weatherTemp(cValue, fValue, withUnit) {
    var value = weatherImperial ? fValue : cValue
    if (value === undefined || value === null || value === "") return "—"
    var n = Math.round(Number(value))
    if (!isFinite(n)) return "—"
    var text = Commons.I18n.formatNumber(n) + "°"
    return withUnit === false ? text : text + (weatherImperial ? "F" : "C")
  }

  function applyWeatherForecast(raw) {
    var report = Weather.parseWttr(raw, Sanitize.plain)
    if (!report) return
    weatherReport = report
    weatherOpenMeteoDays = []
    var lat = weatherReport.latitude
    var lon = weatherReport.longitude
    if (!(lat !== null && lon !== null && isFinite(lat) && isFinite(lon))) {
      var loc = weatherLocation || {}
      lat = loc.latitude === null || loc.latitude === undefined ? NaN : Number(loc.latitude)
      lon = loc.longitude === null || loc.longitude === undefined ? NaN : Number(loc.longitude)
    }
    if (isFinite(lat) && isFinite(lon) && Math.abs(lat) <= 90 && Math.abs(lon) <= 180)
      startWeatherOpenMeteo(lat, lon)
  }

  function startWeatherOpenMeteo(lat, lon) {
    if (weatherOpenMeteoProc.running) return
    // Both values are validated numbers, so the URL carries no free text.
    var latText = String(Math.round(lat * 10000) / 10000)
    var lonText = String(Math.round(lon * 10000) / 10000)
    weatherOpenMeteoProc.command = ["curl", "-fsS", "--max-time", "10", "--max-filesize", "204800",
      "https://api.open-meteo.com/v1/forecast?latitude=" + latText + "&longitude=" + lonText
      + "&daily=weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,uv_index_max,precipitation_sum,precipitation_probability_max,wind_speed_10m_max&forecast_days=5&timezone=auto"]
    weatherOpenMeteoProc.running = true
  }

  function applyWeatherOpenMeteo(raw) {
    var parsed = Weather.parseOpenMeteo(raw, Sanitize.plain)
    if (parsed && Array.isArray(parsed.days) && parsed.days.length > 0) weatherOpenMeteoDays = parsed.days
  }

  function applyWeatherLocation(raw) {
    var previous = JSON.stringify(weatherLocation)
    weatherLocation = Weather.parseLocationFile(raw, Sanitize.plain)
    if (opened && JSON.stringify(weatherLocation) !== previous) refreshWeather()
  }

  // ---- wallpaper and theme --------------------------------------------
  property string themeName: ""
  property int wallpaperToken: 0
  property string shownWallpaper: ""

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

  // ---- actions ---------------------------------------------------------
  function runFixed(argv) {
    if (!argv || argv.length === 0) return
    var safe = []
    for (var i = 0; i < argv.length && i < 12; i++) safe.push(String(argv[i]))
    Quickshell.execDetached(safe)
  }

  function openBuiltin(id) {
    if (["omarchy.audio", "omarchy.bluetooth", "omarchy.clock", "omarchy.monitor",
         "omarchy.network", "omarchy.power", "omarchy.weather"].indexOf(id) === -1) return
    root.close()
    runFixed(["omarchy-shell", "shell", "summon", id])
  }

  function openSettings() {
    root.close()
    runFixed(["omasettings"])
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
    if (id === "shell") runFixed(["omarchy", "restart", "shell"])
    else if (id === "suspend") runFixed(["/usr/bin/systemctl", "suspend"])
    else if (id === "logout") runFixed(["omarchy", "system", "logout"])
    else if (id === "reboot") runFixed(["omarchy", "system", "reboot"])
    else if (id === "shutdown") runFixed(["omarchy", "system", "shutdown"])
    root.close()
  }

  // ---- calendar --------------------------------------------------------
  property int viewYear: now.getFullYear()
  property int viewMonth: now.getMonth()
  property string selectedDayKey: Calendar.keyForDate(new Date())

  readonly property var calendarWeekdayIndices: Calendar.weekdayOrder(formatLocale.firstDayOfWeek)
  readonly property var calendarWeeks: Calendar.monthGrid(viewYear, viewMonth, formatLocale.firstDayOfWeek, todayKey)
  readonly property string monthTitle: t("calendar.monthYear")
    .arg(formatLocale.standaloneMonthName(viewMonth, Locale.LongFormat))
    .arg(String(viewYear))
  readonly property string selectedDayLabel: {
    if (selectedDayKey === "") return ""
    var parts = selectedDayKey.split("-")
    if (parts.length !== 3) return ""
    var date = new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]))
    return date.toLocaleDateString(formatLocale, "dddd d MMMM yyyy")
  }

  function moveMonth(delta) {
    var next = Calendar.stepMonth(viewYear, viewMonth, delta)
    viewYear = next.year
    viewMonth = next.month
  }

  function goToToday() {
    viewYear = now.getFullYear()
    viewMonth = now.getMonth()
    selectedDayKey = todayKey
  }

  // ---- shortcuts -------------------------------------------------------
  // Match Omarchy's audio widget: Font Awesome volume levels, one fixed
  // muted glyph, and no sink treated like silence.
  function outputGlyph() {
    if (outputMuted || outputPercent <= 0) return Glyphs.volumeOff
    if (outputPercent >= 67) return Glyphs.volumeHigh
    if (outputPercent >= 34) return Glyphs.volumeMedium
    return Glyphs.volumeLow
  }

  function shortcutGlyph(id) {
    if (id === "wifi") return wifiGlyph(wifiSignal)
    if (id === "bluetooth") return bluetoothOn ? Glyphs.bluetooth : Glyphs.bluetoothOff
    if (id === "nightlight") return Glyphs.night
    if (id === "dnd") return Glyphs.bellOff
    if (id === "caffeine") return Glyphs.coffee
    if (id === "audio") return outputGlyph()
    if (id === "media") return mediaPlaying ? Glyphs.pause : Glyphs.play
    if (id === "weather") return weatherGlyph
    if (id === "wallpaper") return Glyphs.wallpaper
    if (id === "time") return Glyphs.clock
    if (id === "power") return batteryGlyph()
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
    return t("shortcut." + id)
  }

  function shortcutPage(id) {
    if (id === "wifi") return "network"
    if (id === "nightlight") return "monitor"
    if (id === "dnd") return "notifications"
    if (id === "caffeine") return "power"
    return id
  }

  function activateShortcut(id, right) {
    if (right) {
      showTab(shortcutPage(id))
      return
    }
    if (id === "wifi") toggleWifi()
    else if (id === "bluetooth") toggleBluetooth()
    else if (id === "nightlight") toggleNightlight()
    else if (id === "dnd") toggleDnd()
    else if (id === "caffeine") toggleCaffeine()
    else if (id === "audio") toggleMute()
    else if (id === "media") {
      if (mediaAvailable("playPause")) mediaAction("playPause")
      else showTab("media")
    }
    else if (id === "power") cycleProfile()
    else showTab(id)
  }

  function moveShortcut(step) {
    var count = shortcutIds.length
    if (count === 0) return
    shortcutCursor = (shortcutCursor + step + count) % count
  }

  function tabGlyph(id) {
    if (id === "home") return Glyphs.home
    if (id === "media") return Glyphs.music
    if (id === "audio") return outputGlyph()
    if (id === "monitor") return (Quickshell.screens && Quickshell.screens.length > 1) ? Glyphs.monitorMultiple : Glyphs.monitor
    if (id === "network") return networkGlyph()
    if (id === "bluetooth") return bluetoothOn ? Glyphs.bluetooth : Glyphs.bluetoothOff
    if (id === "weather") return weatherGlyph
    if (id === "time") return Glyphs.clock
    if (id === "notifications") return Glyphs.bellOff
    if (id === "power") return batteryGlyph()
    if (id === "wallpaper") return Glyphs.wallpaper
    if (id === "system") return Glyphs.chart
    if (id === "session") return Glyphs.logout
    return Glyphs.viewDashboard
  }

  // ---- open and close --------------------------------------------------
  // Every open lands on Home (or the first visible tab when Home is hidden),
  // never on the page left behind by the last open.
  function resetToHome() {
    var list = tabIds
    var target = list.indexOf("home") !== -1 ? "home" : (list.length > 0 ? list[0] : "home")
    armedAction = ""
    shortcutCursor = 0
    if (tab !== target) tab = target
  }

  function open() {
    resetToHome()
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
    if (bar && typeof bar.switchPanelFrom === "function")
      return bar.switchPanelFrom(barIdentity, direction)
    return false
  }

  function showTab(id) {
    if (tabIds.indexOf(id) === -1) return
    armedAction = ""
    tab = id
  }

  function moveTab(step) {
    var list = tabIds
    if (list.length === 0) return
    var index = list.indexOf(tab)
    if (index < 0) index = 0
    showTab(list[(index + step + list.length) % list.length])
  }

  // ---- sidebar order ---------------------------------------------------
  property string dragTabId: ""
  property real dragOffset: 0
  property int dragToIndex: -1
  readonly property bool draggingTab: dragTabId !== ""
  readonly property int dragFromIndex: draggingTab ? tabIds.indexOf(dragTabId) : -1

  function beginTabDrag(id) {
    var index = tabIds.indexOf(String(id))
    if (index < 0 || tabIds.length < 2) return
    dragTabId = String(id)
    dragOffset = 0
    dragToIndex = index
  }

  function updateTabDrag(deltaY, rowHeight, spacing) {
    if (!draggingTab) return
    var pitch = Number(rowHeight) + Number(spacing)
    if (!(pitch > 0)) return
    var from = tabIds.indexOf(dragTabId)
    if (from < 0) return
    dragOffset = deltaY
    var center = from * pitch + deltaY + Number(rowHeight) / 2
    var target = Math.floor(center / pitch)
    dragToIndex = Math.max(0, Math.min(tabIds.length - 1, target))
  }

  function cancelTabDrag() {
    dragTabId = ""
    dragOffset = 0
    dragToIndex = -1
  }

  function endTabDrag() {
    if (!draggingTab) return
    var from = tabIds.indexOf(dragTabId)
    var to = dragToIndex
    var next = Tabs.moveId(tabIds, from, to)
    cancelTabDrag()
    if (from < 0 || to < 0 || to === from || next.length === 0) return
    savedTabOrder = next
    persistTabOrder(next)
  }

  function persistTabOrder(list) {
    if (!Array.isArray(list) || list.length === 0) return
    var json = JSON.stringify(list)
    if (json.length > 2000) return
    // The ids come from allTabIds, and the script reads its path and payload
    // from positional argv rather than string interpolation.
    runFixed(["/bin/sh", "-c",
      "umask 077; mkdir -p \"$1\" && printf '%s\\n' \"$2\" > \"$1/tab-order.json.tmp\" && mv -f \"$1/tab-order.json.tmp\" \"$1/tab-order.json\"",
      "sh", controlStateDir, json])
  }

  function applySavedTabOrder(raw) {
    var parsed = Tabs.parseOrder(raw)
    if (JSON.stringify(parsed) === JSON.stringify(savedTabOrder)) return
    savedTabOrder = parsed
  }

  function moveWifiCursor(delta) {
    var count = wifiRows.length
    if (count === 0) { wifiCursor = -1; return }
    if (wifiCursor < 0) wifiCursor = delta > 0 ? 0 : count - 1
    else wifiCursor = (wifiCursor + delta + count) % count
  }

  function moveBluetoothCursor(delta) {
    var count = bluetoothFlatRows.length
    if (count === 0) { bluetoothCursor = -1; return }
    if (bluetoothCursor < 0) bluetoothCursor = delta > 0 ? 0 : count - 1
    else bluetoothCursor = (bluetoothCursor + delta + count) % count
  }

  function horizontalAction(delta) {
    if (delta === 0) return
    if (tab === "home") moveShortcut(delta > 0 ? 1 : -1)
    else if (tab === "time") moveMonth(delta > 0 ? 1 : -1)
    else if (tab === "media") mediaAction(delta > 0 ? "next" : "previous")
    else if (tab === "audio") nudgeOutputVolume(delta > 0 ? 0.05 : -0.05)
    else if (tab === "monitor" && brightnessAvailable) previewBrightness(brightnessPercent + delta * 5)
    else if (tab === "network") moveWifiCursor(delta > 0 ? 1 : -1)
    else if (tab === "bluetooth") moveBluetoothCursor(delta > 0 ? 1 : -1)
    else if (tab === "power") cycleProfile()
    else if (tab === "wallpaper" && delta > 0) nextBackground()
  }

  function activateCurrent(modifiers) {
    if (tab === "home") {
      if (shortcutIds.length > 0)
        activateShortcut(shortcutIds[shortcutCursor], !!(modifiers & Qt.ShiftModifier))
    } else if (tab === "media") {
      mediaAction("playPause")
    } else if (tab === "audio") {
      toggleMute()
    } else if (tab === "monitor") {
      toggleNightlight()
    } else if (tab === "network") {
      if (wifiCursor >= 0 && wifiCursor < wifiRows.length) wifiRowAction(wifiRows[wifiCursor])
      else toggleWifi()
    } else if (tab === "bluetooth") {
      if (bluetoothCursor >= 0 && bluetoothCursor < bluetoothFlatRows.length) bluetoothRowAction(bluetoothFlatRows[bluetoothCursor])
      else toggleBluetooth()
    } else if (tab === "power") {
      cycleProfile()
    } else if (tab === "notifications") {
      toggleDnd()
    } else if (tab === "time") {
      goToToday()
    } else if (tab === "weather") {
      refreshWeather()
    } else if (tab === "wallpaper") {
      nextBackground()
    } else if (tab === "system") {
      refreshSystem()
    }
  }

  function refreshCurrent() {
    if (tab === "weather") refreshWeather()
    else if (tab === "network") refreshWifi()
    else if (tab === "monitor" || tab === "home") refreshBrightness()
    else if (tab === "system") refreshSystem()
    else if (tab === "wallpaper") wallpaperToken++
  }

  // ---- strings ---------------------------------------------------------
  function t(key) { return strings.t(key) }
  function tn(key, count) { return strings.tn(key, count) }

  onOpenedChanged: {
    if (!opened) {
      cancelTabDrag()
      armedAction = ""
      shownWallpaper = ""
      wifiRefresh.stop()
      wallpaperRefresh.stop()
      batteryInfoRefresh.stop()
      nightlightRefresh.stop()
      dndRefresh.stop()
      caffeineRefresh.stop()
      return
    }
    resetToHome()
    now = new Date()
    goToToday()
    reloadShownWallpaper()
    refreshWeather()
    refreshWifi()
    refreshBrightness()
    refreshBatteryInfo()
    refreshToggleStates()
    if (tab === "system") refreshSystem()
  }

  onTabChanged: {
    armedAction = ""
    wifiCursor = -1
    bluetoothCursor = -1
    if (!opened) return
    if (tab === "system") refreshSystem()
    if (tab === "monitor" || tab === "home") refreshBrightness()
    if (tab === "power") refreshBatteryInfo()
  }

  onBatteryPresentChanged: if (batteryPresent) refreshBatteryInfo()

  onWallpaperTokenChanged: reloadShownWallpaper()
  onPreloadChanged: if (preload) panel.ensureContent()
  Component.onCompleted: if (preload) panel.ensureContent()

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  // ---- timers ----------------------------------------------------------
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

  Timer {
    interval: 15000
    repeat: true
    running: root.opened
    onTriggered: {
      root.wifiTick++
      root.refreshWifi()
      root.refreshToggleStates()
    }
  }

  Timer {
    interval: 600000
    repeat: true
    running: root.opened
    onTriggered: root.refreshWeather()
  }

  Timer {
    interval: 5000
    repeat: true
    running: root.opened && root.brightnessAvailable && (root.tab === "home" || root.tab === "monitor")
    onTriggered: root.refreshBrightness()
  }

  Timer {
    interval: 2000
    repeat: true
    running: root.opened && root.tab === "system"
    onTriggered: root.refreshSystem()
  }

  Timer {
    id: brightnessDebounce
    interval: 180
    onTriggered: root.setBrightnessNow(root.brightnessPercent)
  }

  Timer {
    id: bluetoothPendingTimer
    interval: 15000
    onTriggered: root.clearBluetoothPending()
  }

  Timer {
    id: batteryInfoRefresh
    interval: 900
    onTriggered: root.refreshBatteryInfo()
  }

  Timer {
    id: nightlightRefresh
    interval: 900
    onTriggered: root.refreshNightlight()
  }

  Timer {
    id: dndRefresh
    interval: 500
    onTriggered: root.refreshDnd()
  }

  Timer {
    id: caffeineRefresh
    interval: 600
    onTriggered: root.refreshCaffeine()
  }

  Timer {
    interval: 30000
    repeat: true
    running: root.opened && root.tab === "power" && root.batteryPresent
    onTriggered: root.refreshBatteryInfo()
  }

  // ---- processes -------------------------------------------------------
  Process {
    id: weatherProc
    command: ["omarchy-weather-status"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.weatherLine = Sanitize.plain(text, 180)
    }
  }

  Process {
    id: weatherIconProc
    command: ["omarchy-weather-icon"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyWeatherGlyph(text)
    }
  }

  Process {
    id: weatherForecastProc
    command: ["curl", "-fsS", "--max-time", "10", "--max-filesize", "262144", root.weatherForecastUrl]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyWeatherForecast(text)
    }
  }

  Process {
    id: weatherOpenMeteoProc
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyWeatherOpenMeteo(text)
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

  Process {
    id: monitorStateProc
    command: ["omarchy-monitor-state"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyMonitorState(text)
    }
  }

  Process {
    id: brightnessSetProc
    onExited: {
      if (root.pendingBrightness < 0) return
      var next = root.pendingBrightness
      root.pendingBrightness = -1
      root.setBrightnessNow(next)
    }
  }

  Process {
    id: batteryInfoProc
    command: ["omarchy-battery-status", "--shell"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.batteryInfo = Stats.parseKeyValues(text)
    }
  }

  Process {
    id: nightlightStatusProc
    command: ["omarchy-toggle-nightlight", "--status"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyNightlightStatus(text)
    }
  }

  Process {
    id: dndStatusProc
    command: ["omarchy-shell", "notifications", "isDnd"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyDndStatus(text)
    }
  }

  Process {
    id: idleStatusProc
    command: ["omarchy-toggle-idle", "--status"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: root.applyCaffeineStatus(text)
    }
  }

  // ---- files -----------------------------------------------------------
  FileView {
    id: weatherLocationFile
    path: root.weatherLocationPath
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.applyWeatherLocation(text())
    onLoadFailed: root.applyWeatherLocation("")
  }

  FileView {
    id: hostFile
    path: "/etc/hostname"
    onLoaded: root.hostName = Sanitize.plain(text(), 64)
  }

  FileView {
    id: osFile
    path: "/etc/os-release"
    onLoaded: root.osName = Sanitize.plain(Stats.parseOsRelease(text()), 80)
  }

  FileView {
    id: kernelFile
    path: "/proc/sys/kernel/osrelease"
    onLoaded: root.kernelVersion = Sanitize.plain(text(), 48)
  }

  FileView {
    id: cpuFile
    path: "/proc/cpuinfo"
    onLoaded: root.cpuModel = Sanitize.plain(Stats.parseCpuModel(text()), 96)
  }

  FileView {
    id: memFile
    path: "/proc/meminfo"
    onLoaded: root.applyMeminfo(text())
  }

  FileView {
    id: loadFile
    path: "/proc/loadavg"
    onLoaded: root.loadAvg = Stats.parseLoadavg(text())
  }

  FileView {
    id: uptimeFile
    path: "/proc/uptime"
    onLoaded: root.uptimeSeconds = Stats.parseUptime(text())
  }

  FileView {
    id: statFile
    path: "/proc/stat"
    onLoaded: root.applyCpuStat(text())
  }

  FileView {
    id: netFile
    path: "/proc/net/dev"
    onLoaded: root.applyNetDev(text())
  }

  FileView {
    id: notificationHistoryFile
    path: root.notificationHistoryPath
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.applyNotificationHistory(text())
    onLoadFailed: root.notificationHistory = []
  }

  FileView {
    id: tabOrderFile
    path: root.tabOrderPath
    watchChanges: true
    printErrors: false
    onFileChanged: reload()
    onLoaded: root.applySavedTabOrder(text())
    onLoadFailed: root.applySavedTabOrder("")
  }

  FileView {
    id: avatarFile
    path: root.avatarPath
    printErrors: false
    onLoaded: root.avatarExists = true
    onLoadFailed: root.avatarExists = false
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

  // ---- colours ---------------------------------------------------------
  readonly property color ink: Commons.Color.popups.text
  readonly property color dimInk: Util.alpha(ink, 0.60)
  readonly property color faintInk: Util.alpha(ink, 0.38)
  readonly property color cardFill: Style.normalFillFor(ink, Commons.Color.accent)
  readonly property color cardHover: Style.hoverFillFor(ink, Commons.Color.accent)
  readonly property color cardLine: Style.normalBorderFor(ink, Commons.Color.accent)
  readonly property color litFill: Style.selectedFillFor(ink, Commons.Color.accent)
  // Tonal surfaces derived from the live theme ink and accent, so a theme
  // switch that pushes new colors through Commons.Color restyles the panel.
  readonly property color surface: Util.alpha(ink, 0.055)
  readonly property color surfaceRaised: Util.alpha(ink, 0.085)
  readonly property color hairline: Util.alpha(ink, 0.075)
  readonly property color accentSoft: Util.alpha(Commons.Color.accent, 0.14)
  readonly property color accentLine: Util.alpha(Commons.Color.accent, 0.34)
  readonly property color accent: Commons.Color.accent
  readonly property color urgent: Commons.Color.urgent
  readonly property color warning: Commons.Color.warning

  // ---- panel -----------------------------------------------------------
  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    centerOnBar: false
    focusTarget: panel.loadedContent
    contentWidth: panel.fittedContentWidth(Style.space(root.configuredWidth))
    contentHeight: panel.fittedContentHeight(panel.loadedContentHeight)

    content: PanelKeyCatcher {
      id: keyCatcher
      implicitWidth: Style.space(root.configuredWidth) - Style.space(32)
      // Session sets the common frame. Keep room for every navigation row
      // during the first layout pass, before the session column is measured.
      implicitHeight: Math.max(Style.space(460), Math.ceil(sessionPage.implicitHeight))
      anchors.fill: parent

      onMoveRequested: function(dx, dy) {
        if (dy !== 0) root.moveTab(dy > 0 ? 1 : -1)
        else root.horizontalAction(dx)
      }
      onActivateRequested: function(modifiers) { root.activateCurrent(modifiers) }
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }
      onTextKey: function(text, modifiers) {
        if (text === "r") root.refreshCurrent()
        else if (text === "m") root.toggleMute()
      }

      Row {
        anchors.fill: parent
        spacing: Style.space(12)

        Item {
          id: sidebar
          width: root.sidebarWidth
          height: parent.height
          visible: width > 0

          Rectangle {
            id: rail
            anchors.fill: parent
            radius: Style.cornerRadius
            color: Util.alpha(root.ink, 0.04)
            border.width: Math.max(1, Style.space(1))
            border.color: Util.alpha(root.ink, 0.06)

            readonly property int pad: Style.space(5)
            readonly property int rowSpacing: Style.space(3)

            ListView {
              id: sidebarFlick
              anchors.top: parent.top
              anchors.topMargin: rail.pad
              anchors.bottom: sidebarFooter.top
              anchors.bottomMargin: Style.space(4)
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.leftMargin: rail.pad
              anchors.rightMargin: rail.pad
              readonly property int rowHeight: Math.max(Style.space(26), Math.min(Style.space(36), Math.floor((height + rail.rowSpacing) / Math.max(1, root.tabIds.length)) - rail.rowSpacing))
              clip: true
              boundsBehavior: Flickable.StopAtBounds
              interactive: false
              spacing: rail.rowSpacing
              keyNavigationEnabled: false
              model: root.tabIds
              currentIndex: root.tabIds.indexOf(root.tab)
              function revealCurrent() {
                if (currentIndex >= 0 && height > 0) positionViewAtIndex(currentIndex, ListView.Contain)
              }
              onCurrentIndexChanged: revealCurrent()
              onHeightChanged: Qt.callLater(revealCurrent)

              delegate: Item {
                id: tabRow
                required property string modelData
                required property int index
                width: sidebarFlick.width
                height: sidebarFlick.rowHeight
                readonly property real pitch: sidebarFlick.rowHeight + sidebarFlick.spacing
                readonly property bool lifted: root.draggingTab && root.dragFromIndex === index
                readonly property real slotShift: {
                  if (!root.draggingTab) return 0
                  if (lifted) return 0
                  var from = root.dragFromIndex
                  if (from < root.dragToIndex && index > from && index <= root.dragToIndex) return -pitch
                  if (from > root.dragToIndex && index < from && index >= root.dragToIndex) return pitch
                  return 0
                }

                RailButton {
                  anchors.fill: parent
                  z: tabRow.lifted ? 2 : 0
                  glyph: root.tabGlyph(modelData)
                  label: root.t("tab." + modelData)
                  active: root.tab === modelData
                  expanded: root.sidebarStyle === "full"
                  draggable: root.tabIds.length > 1
                  foreground: root.ink
                  transform: Translate {
                    y: tabRow.lifted ? root.dragOffset : tabRow.slotShift
                    Behavior on y {
                      enabled: !tabRow.lifted
                      NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic }
                    }
                  }
                  onClicked: root.showTab(modelData)
                  onDragStarted: root.beginTabDrag(tabRow.modelData)
                  onDragMoved: function(deltaY) { root.updateTabDrag(deltaY, sidebarFlick.rowHeight, sidebarFlick.spacing) }
                  onDragFinished: root.endTabDrag()
                }
              }
            }

            Rectangle {
              anchors.bottom: sidebarFooter.top
              anchors.bottomMargin: Style.space(3)
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.leftMargin: Style.space(9)
              anchors.rightMargin: Style.space(9)
              height: Math.max(1, Style.space(1))
              color: Util.alpha(root.ink, 0.08)
            }

            Item {
              id: sidebarFooter
              anchors.bottom: parent.bottom
              anchors.bottomMargin: rail.pad
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.leftMargin: rail.pad
              anchors.rightMargin: rail.pad
              height: Style.space(32)

              RailButton {
                anchors.fill: parent
                glyph: Glyphs.cog
                label: root.t("settings.open")
                expanded: root.sidebarStyle === "full"
                foreground: root.ink
                onClicked: root.openSettings()
              }
            }
          }
        }

        Item {
          id: pages
          width: parent.width - (sidebar.visible ? sidebar.width + parent.spacing : 0)
          height: parent.height

          HomePage {
            id: homePage
            anchors.fill: parent
            host: root
            visible: root.tab === "home"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
          }

          MediaPage {
            id: mediaPage
            anchors.fill: parent
            host: root
            visible: root.tab === "media"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
          }

          AudioPage {
            id: audioPage
            anchors.fill: parent
            host: root
            visible: root.tab === "audio"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
          }

          MonitorPage {
            id: monitorPage
            anchors.fill: parent
            host: root
            visible: root.tab === "monitor"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
          }

          NetworkPage {
            id: networkPage
            anchors.fill: parent
            host: root
            visible: root.tab === "network"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
          }

          BluetoothPage {
            id: bluetoothPage
            anchors.fill: parent
            host: root
            visible: root.tab === "bluetooth"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
          }

          WeatherPage {
            id: weatherPage
            anchors.fill: parent
            host: root
            visible: root.tab === "weather"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
          }

          CalendarPage {
            id: timePage
            anchors.fill: parent
            host: root
            visible: root.tab === "time"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
          }

          NotificationsPage {
            id: notificationsPage
            anchors.fill: parent
            host: root
            visible: root.tab === "notifications"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
          }

          PowerPage {
            id: powerPage
            anchors.fill: parent
            host: root
            visible: root.tab === "power"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
          }

          WallpaperPage {
            id: wallpaperPage
            anchors.fill: parent
            host: root
            visible: root.tab === "wallpaper"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
          }

          SystemPage {
            id: systemPage
            anchors.fill: parent
            host: root
            visible: root.tab === "system"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
          }

          SessionPage {
            id: sessionPage
            anchors.fill: parent
            host: root
            visible: root.tab === "session"
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Style.duration(140); easing.type: Easing.OutCubic } }
          }
        }
      }
    }
  }
}
