import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

Item {
  id: page
  property var host: null

  readonly property int gap: Style.space(10)
  readonly property int curve: Style.cornerRadius
  readonly property bool narrow: width < Style.space(510)
  readonly property int fixedHeight: header.height + levels.height + shortcutGrid.height + mediaCard.height + gap * 4
  implicitHeight: fixedHeight + Style.space(100)

  component Label: Text {
    textFormat: Text.PlainText
    font.family: Style.font.family
    font.pixelSize: Style.font.body
    color: page.host.ink
    elide: Text.ElideRight
  }

  readonly property var mediaPlayer: visible && host && host.opened ? host.activePlayer : null
  readonly property real durationSeconds: mediaPlayer && mediaPlayer.positionSupported && mediaPlayer.lengthSupported
    && isFinite(mediaPlayer.length) && mediaPlayer.length > 0 ? mediaPlayer.length : 0
  Timer {
    id: mediaTick
    property int tick: 0
    interval: 1000
    repeat: true
    running: page.durationSeconds > 0 && !!page.mediaPlayer && page.mediaPlayer.isPlaying
    onTriggered: tick++
  }
  readonly property real elapsedSeconds: {
    if (!durationSeconds || !mediaPlayer) return 0
    if (mediaPlayer.isPlaying) mediaTick.tick
    return Math.min(durationSeconds, Math.max(0, Number(mediaPlayer.position) || 0))
  }
  readonly property string playerSwitchLabel: {
    var rows = host ? host.playerRows : []
    var label = host ? host.activePlayerLabel : ""
    if (rows.length > 1) {
      var index = host.activePlayerIndex >= 0 ? host.activePlayerIndex + 1 : 1
      return label + " " + Commons.I18n.formatNumber(index) + "/" + Commons.I18n.formatNumber(rows.length)
    }
    return label
  }

  function timestamp(seconds) {
    var total = Math.floor(seconds)
    var minutes = Math.floor(total / 60)
    var remainder = total % 60
    return Commons.I18n.formatNumber(minutes) + ":" + (remainder < 10 ? Commons.I18n.formatNumber(0) : "") + Commons.I18n.formatNumber(remainder)
  }

  readonly property string dateLabel: host.now.toLocaleDateString(host.formatLocale, host.t("home.compactDateFormat"))
  readonly property string weatherDetail: host.weatherLine || host.t("weather.unavailable")
  readonly property string wifiDetail: !host.wifiOn ? host.t("network.off")
    : !host.wifiConnected ? host.t("network.disconnected")
    : host.wifiSsid || host.t("network.connected")

  component HeaderButton: Button {
    foreground: page.host.ink
    iconSize: Style.font.iconLarge
    horizontalPadding: Style.space(4)
    verticalPadding: Style.space(3)
    Layout.alignment: Qt.AlignVCenter
  }

  component LevelControl: RowLayout {
    id: level

    required property string label
    required property string glyph
    required property int percent
    property bool brightness: false
    property bool muted: false
    signal moved(real value)
    signal released(real value)
    signal secondaryAction()

    readonly property bool live: level.percent >= 0 && !level.muted

    spacing: Style.space(6)

    RoundButton {
      Layout.alignment: Qt.AlignVCenter
      size: Style.space(27)
      glyph: level.glyph
      active: level.live
      foreground: level.live ? page.host.accent : page.host.dimInk
      tooltipText: level.brightness ? level.label + " · " + page.host.t("monitor.open") : level.label + " · " + page.host.t(level.muted ? "audio.unmute" : "audio.mute")
      Accessible.name: tooltipText
      onClicked: level.brightness ? page.host.openBuiltin("omarchy.monitor") : level.secondaryAction()
      onRightClicked: level.brightness ? page.host.openBuiltin("omarchy.monitor") : page.host.showTab("audio")
    }

    PanelSlider {
      Layout.fillWidth: true
      Layout.alignment: Qt.AlignVCenter
      bar: page.host.bar
      enabled: level.percent >= 0
      opacity: level.percent < 0 || level.muted ? 0.5 : 1
      minimum: level.brightness ? 1 : 0
      maximum: level.brightness ? 100 : 1
      integer: level.brightness
      step: level.brightness ? 1 : 0.05
      value: level.brightness ? level.percent : Math.max(0, level.percent) / 100
      trackHeight: Style.space(6)
      trackColor: Util.alpha(page.host.ink, 0.12)
      fillColor: page.host.accent
      knobColor: page.host.accent
      Accessible.name: level.label
      onMoved: function(value) { level.moved(value) }
      onReleased: function(value) { level.released(value) }
      onRightClicked: level.secondaryAction()
    }

    Text {
      Layout.minimumWidth: Style.space(46)
      Layout.alignment: Qt.AlignVCenter
      horizontalAlignment: Text.AlignRight
      textFormat: Text.PlainText
      text: level.percent < 0 ? "—" : level.muted ? page.host.t("audio.muted") : Commons.I18n.formatNumber(level.percent) + "%"
      color: level.muted || level.percent < 0 ? page.host.faintInk : page.host.dimInk
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
    }
  }

  // The scroll area is only needed on short screens or with extra shortcuts.
  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: page.gap
    bottomPadding: 0
    onVisibleChanged: if (!visible) contentY = 0

    RowLayout {
      id: header
      width: parent.width
      height: Style.space(36)
      spacing: Style.space(page.narrow ? 6 : 10)
      Rectangle {
        Layout.preferredWidth: Style.space(34)
        Layout.preferredHeight: Layout.preferredWidth
        radius: width / 2
        color: page.host.accentSoft
        Label {
          anchors.centerIn: parent
          visible: !avatar.ready
          text: page.host.userInitial
          color: page.host.accent
          font.pixelSize: Style.font.heading
          font.bold: true
        }
        RoundImage {
          id: avatar
          anchors.fill: parent
          rounding: width / 2
          source: page.host.avatarSource
          placeholderColor: "transparent"
        }
      }
      ColumnLayout {
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        spacing: 0
        Label {
          Layout.fillWidth: true
          text: page.host.userName
          font.pixelSize: Style.font.title
          font.bold: true
        }
        Label {
          Layout.fillWidth: true
          text: page.host.hostName
          color: page.host.dimInk
          font.pixelSize: Style.font.bodySmall
        }
      }
      Rectangle {
        Layout.preferredWidth: Math.min(Style.space(248), Math.round(page.width * 0.38))
        Layout.preferredHeight: Style.space(32)
        radius: height / 2
        color: searchArea.containsMouse ? page.host.surfaceRaised : page.host.surface
        border.color: searchArea.containsMouse ? page.host.accentLine : page.host.hairline
        RowLayout {
          anchors.fill: parent
          anchors.leftMargin: Style.space(12)
          anchors.rightMargin: Style.space(7)
          spacing: Style.space(8)
          Label {
            text: Glyphs.search
            font.pixelSize: Style.font.iconLarge
            color: page.host.dimInk
          }
          Label {
            Layout.fillWidth: true
            text: page.host.t(page.narrow ? "command.search" : "command.find")
            font.pixelSize: Style.font.bodySmall
            color: page.host.dimInk
          }
          Rectangle {
            Layout.preferredWidth: Style.space(20)
            Layout.preferredHeight: Layout.preferredWidth
            radius: Style.space(5)
            color: page.host.surfaceRaised
            Label { anchors.centerIn: parent; text: "/" }
          }
        }
        MouseArea {
          id: searchArea
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          Accessible.name: page.host.t("command.find")
          onClicked: page.host.searching = true
        }
      }
      HeaderButton {
        visible: page.host.tabIds.indexOf("network") >= 0
        iconText: page.host.networkGlyph()
        tooltipText: page.host.wiredConnected ? page.host.t("network.wired") : page.wifiDetail
        onClicked: page.host.showTab("network")
      }
      HeaderButton {
        visible: page.host.batteryPresent && page.host.tabIds.indexOf("power") >= 0
        iconText: page.host.batteryGlyph()
        text: page.host.batteryPercent >= 0 ? Commons.I18n.formatNumber(page.host.batteryPercent) + "%" : ""
        tooltipText: page.host.batteryStateLabel
        fontSize: Style.font.bodySmall
        onClicked: page.host.showTab("power")
      }
      RoundButton {
        visible: page.host.tabIds.indexOf("session") >= 0
        glyph: Glyphs.power
        foreground: page.host.urgent
        tooltipText: page.host.t("profile.session")
        onClicked: page.host.showTab("session")
      }
    }

    Item {
      id: banner
      width: parent.width
      height: Math.max(Style.space(100), Math.min(Style.space(152), scroll.height - page.fixedHeight))
      readonly property string mode: page.host.setting("banner", "auto")

      WallpaperBanner {
        id: wallpaper
        anchors.fill: parent
        visible: banner.mode !== "orbit"
        posterUrl: visible ? page.host.wallpaperPoster : ""
        videoUrl: visible ? page.host.wallpaperVideo : ""
        onPlaybackLoaded: page.host.optimizeWallpaper()
        play: page.host.opened && banner.mode === "auto"
          && scroll.contentY < banner.y + banner.height
      }
      OrbitScene {
        anchors.fill: parent
        visible: banner.mode === "orbit" || wallpaper.unavailable
      }
      MouseArea {
        anchors.fill: parent
        enabled: page.host.tabIds.indexOf("appearance") >= 0
        cursorShape: Qt.PointingHandCursor
        Accessible.name: page.host.t("tab.appearance")
        onClicked: page.host.showTab("appearance")
      }
      Button {
        height: parent.height
        width: Math.min(Style.space(200), parent.width * 0.39)
        radius: page.curve
        tooltipText: page.host.t("time.open")
        onClicked: page.host.openBuiltin("omarchy.clock")
        Column {
          anchors.verticalCenter: parent.verticalCenter
          anchors.left: parent.left
          anchors.leftMargin: Style.space(page.narrow ? 14 : 22)
          width: parent.width - anchors.leftMargin - Style.space(6)
          spacing: -Style.space(3)
          Label {
            width: parent.width
            text: page.host.now.toLocaleTimeString(page.host.formatLocale, "HH:mm")
            font.pixelSize: Style.space(page.narrow ? 36 : 46)
            font.bold: true
            font.letterSpacing: -Style.space(2)
            fontSizeMode: Text.HorizontalFit
            color: "white"
          }
          Label {
            width: parent.width
            text: page.narrow ? page.dateLabel : page.host.now.toLocaleDateString(page.host.formatLocale, page.host.t("home.dateFormat"))
            font.pixelSize: Style.font.body
            fontSizeMode: Text.HorizontalFit
            color: "white"
          }
        }
      }
      Button {
        anchors.right: parent.right
        height: parent.height
        width: Math.min(Style.space(112), parent.width * 0.24)
        radius: page.curve
        tooltipText: page.weatherDetail
        onClicked: page.host.openBuiltin("omarchy.weather")
        Column {
          anchors.centerIn: parent
          spacing: Style.space(3)
          Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: page.host.weatherGlyph
            font.pixelSize: Style.font.displayLarge
            color: "white"
          }
          Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: page.host.temperature || page.host.t("shortcut.weather")
            font.pixelSize: page.host.temperature ? Style.font.heading : Style.font.body
            font.bold: true
            color: "white"
          }
        }
      }
    }

    // ---- audio and display levels ----------------------------------------
    Rectangle {
      id: levels
      width: parent.width
      height: Math.max(Style.space(50), levelGrid.implicitHeight + Style.space(12))
      radius: page.curve
      color: page.host.surface
      border.width: Math.max(1, Style.space(1))
      border.color: page.host.hairline

      GridLayout {
        id: levelGrid
        anchors.centerIn: parent
        width: parent.width - Style.space(24)
        columns: (host.brightnessAvailable || host.inputPercent >= 0) ? 2 : 1
        columnSpacing: Style.space(16)
        rowSpacing: Style.space(3)

        LevelControl {
          Layout.fillWidth: true
          Layout.preferredWidth: 1
          label: page.host.t("audio.output")
          glyph: page.host.outputGlyph()
          percent: page.host.outputPercent
          muted: page.host.outputMuted
          onMoved: function(value) { page.host.setOutputVolume(value) }
          onSecondaryAction: page.host.toggleMute()
        }

        LevelControl {
          Layout.fillWidth: true
          Layout.preferredWidth: 1
          visible: !page.host.brightnessAvailable && page.host.inputPercent >= 0
          label: page.host.t("audio.input")
          glyph: page.host.inputMuted ? Glyphs.microphoneOff : Glyphs.microphone
          percent: page.host.inputPercent
          muted: page.host.inputMuted
          onMoved: function(value) { page.host.setInputVolume(value) }
          onSecondaryAction: page.host.toggleInputMute()
        }

        LevelControl {
          Layout.fillWidth: true
          Layout.preferredWidth: 1
          visible: page.host.brightnessAvailable
          label: page.host.t("monitor.brightness")
          glyph: Glyphs.brightness
          percent: page.host.brightnessPercent
          brightness: true
          onMoved: function(value) { page.host.previewBrightness(value) }
          onReleased: function(value) { page.host.commitBrightness(value) }
        }
      }
    }

    Grid {
      id: shortcutGrid
      width: parent.width
      spacing: Style.space(8)
      readonly property int count: page.host.shortcutIds.length
      readonly property int maxColumns: width < Style.space(456) ? 3 : width >= Style.space(790) && count > 8 ? 6 : 4
      columns: Math.ceil(count / Math.ceil(count / maxColumns))
      readonly property int lines: Math.ceil(count / columns)
      readonly property real cellHeight: Style.space(page.host.showShortcutLabels && lines <= 2 ? 58 : 48)
      height: cellHeight * lines + spacing * (lines - 1)
      Repeater {
        model: page.host.shortcutIds
        delegate: ShortcutTile {
          required property string modelData
          required property int index
          host: page.host
          position: index
          shortcut: modelData
          width: (shortcutGrid.width - shortcutGrid.spacing * (shortcutGrid.columns - 1)) / shortcutGrid.columns
          height: shortcutGrid.cellHeight
          onFocusedChanged: if (focused) {
            var top = shortcutGrid.y + y
            if (top < scroll.contentY) scroll.contentY = top
            else if (top + height > scroll.contentY + scroll.height) scroll.contentY = top + height - scroll.height
          }
        }
      }
    }

    Rectangle {
      id: mediaCard
      width: parent.width
      height: Style.space(90)
      radius: page.curve
      color: page.host.surface
      border.width: Math.max(1, Style.space(1))
      border.color: page.host.hairline

      RowLayout {
        visible: !page.host.activePlayer
        anchors.fill: parent
        anchors.margins: Style.space(12)
        spacing: Style.space(12)
        RoundImage {
          Layout.preferredWidth: Style.space(page.narrow ? 72 : 108)
          Layout.fillHeight: true
          source: visible ? page.host.wallpaperPoster : ""
          placeholderGlyph: Glyphs.image
          rounding: Math.max(4, page.curve - 4)
        }
        ColumnLayout {
          Layout.fillWidth: true
          spacing: Style.space(2)
          Label {
            Layout.fillWidth: true
            text: page.host.t("home.desktop")
            font.bold: true
            font.pixelSize: Style.font.subtitle
          }
          Label {
            Layout.fillWidth: true
            text: page.host.themeName
            font.pixelSize: Style.font.bodySmall
            color: page.host.dimInk
          }
        }
        ChoiceButton {
          compact: true
          Layout.preferredWidth: page.narrow ? Style.space(36) : implicitWidth
          glyph: Glyphs.palette
          text: page.narrow ? "" : page.host.t("appearance.chooseTheme")
          tooltipText: page.host.t("command.theme")
          onClicked: page.host.chooseTheme()
        }
        ChoiceButton {
          compact: true
          Layout.preferredWidth: page.narrow ? Style.space(36) : implicitWidth
          glyph: Glyphs.image
          text: page.narrow ? "" : page.host.t("appearance.chooseBackground")
          tooltipText: page.host.t("command.background")
          onClicked: page.host.chooseBackground()
        }
        ChoiceButton {
          compact: true
          Layout.preferredWidth: page.narrow ? Style.space(36) : implicitWidth
          glyph: Glyphs.refresh
          text: page.narrow ? "" : page.host.t("appearance.nextBackground")
          tooltipText: page.host.t("command.next")
          onClicked: page.host.nextBackground()
        }
      }

      RowLayout {
        visible: !!page.host.activePlayer
        anchors.fill: parent
        anchors.margins: Style.space(11)
        spacing: Style.space(12)
        Item {
          Layout.preferredWidth: Style.space(page.narrow ? 50 : 66)
          Layout.preferredHeight: Layout.preferredWidth
          // A record sleeve fallback for players that provide no local art.
          Rectangle {
            anchors.fill: parent
            visible: !cover.ready
            radius: Math.max(4, page.curve - 4)
            gradient: Gradient {
              GradientStop { position: 0; color: page.host.accent }
              GradientStop { position: 1; color: page.host.warning }
            }
            Rectangle {
              anchors.centerIn: parent
              width: parent.width * 0.84
              height: width
              radius: width / 2
              color: "#161622"
              Repeater {
                model: 5
                Rectangle {
                  required property int index
                  anchors.centerIn: parent
                  width: parent.width * (0.52 + index * 0.095)
                  height: width
                  radius: width / 2
                  color: "transparent"
                  border.color: Util.alpha(page.host.accent, 0.28)
                }
              }
              Rectangle {
                anchors.centerIn: parent
                width: parent.width * 0.39
                height: width
                radius: width / 2
                color: page.host.accent
                Rectangle {
                  anchors.centerIn: parent
                  width: parent.width * 0.2
                  height: width
                  radius: width / 2
                  color: "#161622"
                }
              }
            }
          }
          RoundImage {
            id: cover
            anchors.fill: parent
            rounding: Math.max(4, page.curve - 4)
            source: visible && page.host.opened ? page.host.artSource : ""
            placeholderColor: "transparent"
          }
        }
        ColumnLayout {
          Layout.fillWidth: true
          Layout.minimumWidth: 0
          spacing: Style.space(2)
          Label {
            Layout.fillWidth: true
            text: page.host.hasMedia ? page.host.trackTitle || page.host.t("home.unknownTrack") : page.host.t("home.nothingPlaying")
            font.bold: true
            font.pixelSize: Style.font.subtitle
          }
          Label {
            Layout.fillWidth: true
            text: page.host.trackArtist || page.host.activePlayerLabel
            color: page.host.dimInk
            font.pixelSize: Style.font.bodySmall
          }
          Item {
            Layout.fillWidth: true
            visible: page.durationSeconds > 0
            Layout.preferredHeight: Math.max(progress.implicitHeight, elapsed.implicitHeight)

            Label {
              id: elapsed
              anchors.left: parent.left
              anchors.verticalCenter: parent.verticalCenter
              color: page.host.dimInk
              font.pixelSize: Style.font.caption
              text: page.timestamp(progress.dragging ? progress.liveValue : page.elapsedSeconds)
            }

            Label {
              id: durationLabel
              anchors.right: parent.right
              anchors.verticalCenter: parent.verticalCenter
              color: page.host.dimInk
              font.pixelSize: Style.font.caption
              text: page.timestamp(page.durationSeconds)
            }

            PanelSlider {
              id: progress
              property var sourcePlayer: null
              property var sourceTrack: null
              anchors.left: elapsed.right
              anchors.right: durationLabel.left
              anchors.margins: Style.space(8)
              anchors.verticalCenter: parent.verticalCenter
              bar: page.host.bar
              minimum: 0
              maximum: Math.max(0.001, page.durationSeconds)
              step: 5
              value: page.elapsedSeconds
              enabled: !!page.mediaPlayer && page.mediaPlayer.canSeek && page.durationSeconds > 0
              opacity: enabled ? 1 : 0.55
              trackColor: Util.alpha(page.host.ink, 0.12)
              fillColor: page.host.accent
              knobColor: page.host.accent
              Accessible.name: page.host.t("media.position")
              onDraggingChanged: if (dragging) {
                sourcePlayer = page.mediaPlayer
                sourceTrack = sourcePlayer ? sourcePlayer.uniqueId : null
              }
              onMoved: if (!dragging) {
                sourcePlayer = page.mediaPlayer
                sourceTrack = sourcePlayer ? sourcePlayer.uniqueId : null
              }
              onReleased: function(seconds) {
                if (enabled && sourcePlayer && sourcePlayer === page.mediaPlayer && sourceTrack === sourcePlayer.uniqueId && isFinite(seconds))
                  sourcePlayer.position = Math.max(0, Math.min(seconds, page.durationSeconds))
                sourcePlayer = null
              }
            }
          }
        }
        ColumnLayout {
          spacing: Style.space(3)
          RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Style.space(5)
            RoundButton {
              glyph: Glyphs.previous
              size: Style.space(page.narrow ? 23 : 27)
              foreground: page.host.ink
              tooltipText: page.host.t("media.previous")
              enabled: page.host.mediaAvailable("previous")
              onClicked: page.host.mediaAction("previous")
            }

            RoundButton {
              glyph: page.host.mediaPlaying ? Glyphs.pause : Glyphs.play
              size: Style.space(page.narrow ? 29 : 33)
              filled: true
              glyphColor: page.host.accentInk
              tooltipText: page.host.t(page.host.mediaPlaying ? "media.pause" : "media.play")
              enabled: page.host.mediaAvailable("playPause")
              onClicked: page.host.mediaAction("playPause")
            }

            RoundButton {
              glyph: Glyphs.next
              size: Style.space(page.narrow ? 23 : 27)
              foreground: page.host.ink
              tooltipText: page.host.t("media.next")
              enabled: page.host.mediaAvailable("next")
              onClicked: page.host.mediaAction("next")
            }

          }
          ChoiceButton {
            Layout.maximumWidth: Style.space(136)
            Layout.alignment: Qt.AlignHCenter
            visible: page.host.playerRows.length > 1 || page.host.preferredPlayerKey !== ""
            compact: true
            glyph: Glyphs.music
            text: page.playerSwitchLabel
            active: page.host.preferredPlayerKey !== ""
            foreground: page.host.ink
            tooltipText: page.host.t("media.switchHint").arg(page.host.activePlayerLabel)
            onClicked: page.host.cycleMediaPlayer(1)
            onRightClicked: page.host.selectMediaPlayer("")
          }
        }
      }
    }
  }
}
