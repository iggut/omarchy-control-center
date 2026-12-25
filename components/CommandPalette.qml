import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../Glyphs.js" as Glyphs
import "Commands.js" as Commands

Item {
  id: finder
  required property var host
  signal dismiss()
  property alias editor: input

  // Only these callbacks can run. Search text never becomes a command or
  // identifier. Session matches lead to the existing confirmation UI.
  readonly property var entries: {
    if (!visible || !host) return []
    var list = []
    var open = host.t("command.open")
    var set = host.t("command.set")
    var toggle = host.t("command.toggle")
    function add(glyph, title, aliases, kind, run, minimum) {
      list.push({ glyph: glyph, title: title, aliases: aliases, kind: kind, run: run, minimum: minimum })
    }
    var synonyms = {
      home: "dashboard shortcuts", audio: "volume microphone speakers sound input output",
      network: "wifi internet wireless ethernet", bluetooth: "bt pair devices",
      notifications: "history alerts", power: "cpu ram memory load battery system usage",
      appearance: "wallpaper theme windows layout corners dock bar gaps animations",
      session: "lock logout reboot restart suspend sleep shutdown shut down"
    }
    host.tabIds.forEach(function(id) {
      add(host.tabGlyph(id), host.t("tab." + id), synonyms[id], open, () => host.showTab(id))
    })
    if (host.tabIds.indexOf("home") >= 0)
      add(Glyphs.tune, host.t("edit.title"), "customize reorder quick controls tiles", open, () => host.editingShortcuts = true)
    add(Glyphs.monitor, host.t("monitor.open"), "brightness screens monitors", open, () => host.openBuiltin("omarchy.monitor"))
    add(Glyphs.calendar, host.t("time.open"), "date clock time", open, () => host.openBuiltin("omarchy.clock"))
    add(host.weatherGlyph, host.t("weather.open"), "forecast temperature", open, () => host.openBuiltin("omarchy.weather"))
    add(Glyphs.tune, host.t("audio.open"), "sound volume", open, () => host.openBuiltin("omarchy.audio"))
    add(Glyphs.cog, host.t("settings.open"), "omasettings preferences", open, () => host.openSettings())

    if (host.outputPercent >= 0) {
      add(host.outputGlyph(), host.t(host.outputMuted ? "command.unmuteOutput" : "command.muteOutput"), "sound speaker audio", toggle, () => host.toggleMute())
      add(host.outputGlyph(), host.t("command.volume"), "sound speaker audio output", set, v => host.setOutputVolume(v / 100), 0)
    }
    if (host.inputPercent >= 0) {
      add(Glyphs.microphone, host.t(host.inputMuted ? "command.unmuteInput" : "command.muteInput"), "input", toggle, () => host.toggleInputMute())
      add(Glyphs.microphone, host.t("command.microphone"), "input", set, v => host.setInputVolume(v / 100), 0)
    }
    if (host.brightnessAvailable && host.safeMonitor)
      add(Glyphs.brightness, host.t("monitor.brightness"), "display screen backlight", set, v => host.commitBrightness(v), 1)

    add(Glyphs.bell, host.t("command.dnd"), "dnd silence notifications", toggle, () => host.toggleDnd())
    add(Glyphs.night, host.t("command.night"), "blue light nightlight", toggle, () => host.toggleNightlight())
    add(Glyphs.coffee, host.t("command.awake"), "idle caffeine", toggle, () => host.toggleCaffeine())
    add(host.shortcutGlyph("wifi"), host.t("command.wifi"), "wireless", toggle, () => host.toggleWifi())
    if (host.bluetoothAdapter)
      add(host.shortcutGlyph("bluetooth"), host.t("command.bluetooth"), "bt", toggle, () => host.toggleBluetooth())
    if (host.mediaAvailable("playPause"))
      add(host.shortcutGlyph("media"), host.t(host.mediaPlaying ? "media.pause" : "media.play"), "music media", toggle, () => host.mediaAction("playPause"))
    if (host.tabIds.indexOf("appearance") >= 0) {
      add(Glyphs.palette, host.t("command.theme"), "colors style", open, () => host.chooseTheme())
      add(Glyphs.image, host.t("command.background"), "wallpaper", open, () => host.chooseBackground())
      add(Glyphs.refresh, host.t("command.next"), "wallpaper", set, () => host.nextBackground())
      var layouts = [["dwindle", "appearance.layoutTiling"], ["floating", "appearance.layoutFloating"], ["scrolling", "appearance.layoutScrolling"]]
      layouts.forEach(function(pair) {
        add(Glyphs.layout, host.t("command.change").arg(host.t("appearance.layout")).arg(host.t(pair[1])), pair[0], set, () => host.setWorkspaceLayout(pair[0]))
      })
    }
    if (host.tabIds.indexOf("power") >= 0) {
      host.profileOptions.forEach(function(profile) {
        add(Glyphs.gauge, host.t("command.profile").arg(profile.label), "battery", set, () => host.setProfile(profile.id))
      })
    }
    return list
  }
  readonly property var results: Commands.search(entries, input.text)
  onResultsChanged: {
    matches.currentIndex = results.length ? 0 : -1
    matches.positionViewAtBeginning()
  }
  onVisibleChanged: {
    if (visible) input.forceActiveFocus()
    else input.clear()
  }
  function choose(index) {
    var result = results[index]
    if (!visible || !result) return
    dismiss()
    result.item.run(result.value)
  }

  component Label: Text {
    textFormat: Text.PlainText
    color: finder.host.ink
    font.family: Style.font.family
    font.pixelSize: Style.font.body
    elide: Text.ElideRight
  }

  Rectangle {
    id: searchBox
    width: parent.width
    height: Style.space(48)
    radius: Style.cornerRadius
    color: finder.host.surface
    border.color: finder.host.accent
    RowLayout {
      anchors.fill: parent
      anchors.leftMargin: Style.space(16)
      anchors.rightMargin: Style.space(8)
      spacing: Style.space(12)
      Label {
        text: Glyphs.search
        color: finder.host.accent
        font.pixelSize: Style.font.iconLarge
      }
      TextInput {
        id: input
        Layout.fillWidth: true
        color: finder.host.ink
        clip: true
        maximumLength: 80
        font.family: Style.font.family
        font.pixelSize: Style.font.subtitle
        selectionColor: finder.host.accent
        selectedTextColor: Commons.Color.popups.background
        Accessible.name: finder.host.t("command.find")
        Keys.onPressed: function(event) {
          if (input.inputMethodComposing) return
          var key = event.key
          if (key === Qt.Key_Escape) finder.dismiss()
          else if (key === Qt.Key_Up || key === Qt.Key_Down) {
            var count = finder.results.length
            if (count) matches.currentIndex = (matches.currentIndex + (key === Qt.Key_Down ? 1 : -1) + count) % count
          } else if (key === Qt.Key_Enter || key === Qt.Key_Return) {
            if (!event.isAutoRepeat) finder.choose(matches.currentIndex)
          } else if (key !== Qt.Key_Tab && key !== Qt.Key_Backtab) return
          event.accepted = true
        }
        Label {
          anchors.fill: parent
          visible: !input.text && !input.inputMethodComposing
          text: finder.host.t("command.placeholder")
          color: finder.host.dimInk
        }
      }
      RoundButton {
        glyph: Glyphs.close
        tooltipText: finder.host.t("command.back")
        quiet: true
        onClicked: finder.dismiss()
      }
    }
  }

  ListView {
    id: matches
    anchors.top: searchBox.bottom
    anchors.bottom: help.top
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.topMargin: Style.space(10)
    anchors.bottomMargin: Style.space(6)
    boundsBehavior: Flickable.StopAtBounds
    clip: true
    model: finder.results
    keyNavigationEnabled: false
    highlightMoveDuration: 0
    spacing: Style.space(3)
    delegate: Rectangle {
      id: resultRow
      required property var modelData
      required property int index
      readonly property var entry: modelData.item
      readonly property bool selected: ListView.isCurrentItem
      width: matches.width
      height: Style.space(40)
      radius: Style.cornerRadius
      color: selected ? finder.host.accentSoft : hit.containsMouse ? finder.host.surface : "transparent"
      RowLayout {
        anchors.fill: parent
        anchors.margins: Style.space(10)
        spacing: Style.space(12)
        Label {
          Layout.preferredWidth: Style.space(24)
          horizontalAlignment: Text.AlignHCenter
          text: resultRow.entry.glyph
          font.pixelSize: Style.font.iconLarge
          color: finder.host.accent
        }
        Label {
          Layout.fillWidth: true
          text: resultRow.modelData.value === null ? resultRow.entry.title
            : finder.host.t("command.level").arg(resultRow.entry.title).arg(Commons.I18n.formatNumber(resultRow.modelData.value))
          font.bold: resultRow.selected
        }
        Label {
          text: resultRow.entry.kind
          color: resultRow.selected ? finder.host.accent : finder.host.dimInk
          font.pixelSize: Style.font.bodySmall
        }
        Label {
          text: Glyphs.chevronRight
          color: finder.host.dimInk
        }
      }
      MouseArea {
        id: hit
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        Accessible.name: resultRow.entry.title
        onClicked: finder.choose(resultRow.index)
      }
    }
    WheelScroll { flickable: matches; stepHeight: Style.space(43) }
  }
  Label {
    anchors.centerIn: parent
    visible: !finder.results.length
    text: finder.host.t("command.none")
    color: finder.host.dimInk
  }
  Label {
    id: help
    anchors.bottom: parent.bottom
    anchors.horizontalCenter: parent.horizontalCenter
    text: finder.host.t("command.help")
    font.pixelSize: Style.font.bodySmall
    color: finder.host.dimInk
  }
}
