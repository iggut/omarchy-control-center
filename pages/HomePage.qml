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
  readonly property color onAccent: {
    function linear(c) { return c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4) }
    var c = host.accent
    return 0.2126 * linear(c.r) + 0.7152 * linear(c.g) + 0.0722 * linear(c.b) > 0.179 ? "black" : "white"
  }
  implicitHeight: Style.space(440)

  component Label: Text {
    textFormat: Text.PlainText
    font.family: Style.font.family
    font.pixelSize: Style.font.body
    color: page.host.ink
    elide: Text.ElideRight
  }

  readonly property string dateLabel: host.now.toLocaleDateString(host.formatLocale, host.t("home.compactDateFormat"))
  readonly property string weatherDetail: host.weatherLine || host.t("weather.unavailable")
  readonly property string temperature: {
    var match = weatherDetail.match(/[+\-−]?\d+(?:[.,]\d+)?\s*°\s*[CF]?/)
    return match ? match[0].trim() : ""
  }
  readonly property string wifiDetail: !host.wifiOn ? host.t("network.off")
    : !host.wifiConnected ? host.t("network.disconnected")
    : host.wifiSsid || host.t("network.connected")

  component HeaderButton: Button {
    foreground: "white"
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
      tooltipText: level.brightness ? level.label : level.label + " · " + page.host.t(level.muted ? "audio.unmute" : "audio.mute")
      Accessible.name: tooltipText
      onClicked: level.brightness ? page.host.showTab("monitor") : level.secondaryAction()
      onRightClicked: page.host.showTab(level.brightness ? "monitor" : "audio")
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

  // ---- identity banner --------------------------------------------------
  Rectangle {
    id: banner
    width: parent.width
    height: Style.space(104)
    radius: page.curve
    color: page.host.surface
    clip: true

    RoundImage {
      anchors.fill: parent
      rounding: page.curve
      source: host.shownWallpaper
      placeholderColor: page.host.surface
    }

    Rectangle {
      anchors.fill: parent
      radius: parent.radius
      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: "#d4000000" }
        GradientStop { position: 0.46; color: "#a0000000" }
        GradientStop { position: 0.82; color: "#18000000" }
        GradientStop { position: 1; color: "#00000000" }
      }
    }

    Rectangle {
      anchors.fill: parent
      radius: parent.radius
      color: "transparent"
      border.width: Math.max(1, Style.space(1))
      border.color: Util.alpha("white", 0.10)
    }

    MouseArea {
      anchors.fill: parent
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      Accessible.name: page.host.t("tab.wallpaper")
      onClicked: page.host.showTab("wallpaper")
    }

    RowLayout {
      anchors.fill: parent
      anchors.margins: Style.space(14)
      spacing: Style.space(12)

      Item {
        Layout.preferredWidth: Style.space(60)
        Layout.preferredHeight: Style.space(60)

        Rectangle {
          anchors.fill: parent
          radius: width / 2
          color: page.host.accent

          Label {
            anchors.centerIn: parent
            visible: !avatar.ready
            text: page.host.userInitial
            color: page.onAccent
            font.pixelSize: Style.space(28)
            font.bold: true
          }
        }

        RoundImage {
          id: avatar
          anchors.fill: parent
          anchors.margins: Style.space(2)
          rounding: width / 2
          source: page.host.avatarSource
          placeholderColor: "transparent"
        }
      }

      ColumnLayout {
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        spacing: Style.space(2)

        Label {
          Layout.fillWidth: true
          text: page.host.userName
          font.pixelSize: Style.space(22)
          font.bold: true
          color: "white"
        }

        Label {
          Layout.fillWidth: true
          text: page.host.hostName
          color: Util.alpha("white", 0.78)
          font.pixelSize: Style.font.caption
        }
      }

      Rectangle {
        Layout.alignment: Qt.AlignVCenter
        Layout.preferredWidth: actions.implicitWidth + Style.space(10)
        Layout.preferredHeight: Style.space(38)
        radius: height / 2
        color: "#66000000"
        border.width: Math.max(1, Style.space(1))
        border.color: Util.alpha("white", 0.14)

        RowLayout {
          id: actions
          anchors.centerIn: parent
          spacing: Style.space(page.narrow ? 3 : 8)

          HeaderButton {
            iconText: page.host.wifiGlyph(page.host.wifiSignal)
            tooltipText: page.wifiDetail
            onClicked: page.host.showTab("network")
          }

          HeaderButton {
            visible: page.host.batteryPresent
            iconText: page.host.batteryGlyph()
            text: page.width >= Style.space(365) && page.host.batteryPercent >= 0
              ? Commons.I18n.formatNumber(page.host.batteryPercent) + "%" : ""
            tooltipText: page.host.batteryStateLabel
            fontSize: Style.font.caption
            onClicked: page.host.showTab("power")
          }

          HeaderButton {
            iconText: Glyphs.cog
            tooltipText: page.host.t("settings.open")
            onClicked: page.host.openSettings()
          }

          HeaderButton {
            iconText: Glyphs.logout
            tooltipText: page.host.t("profile.session")
            onClicked: page.host.showTab("session")
          }
        }
      }
    }
  }

  // ---- audio and display levels ----------------------------------------
  Rectangle {
    id: levels
    anchors.top: banner.bottom
    anchors.topMargin: page.gap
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
        glyph: page.host.outputMuted ? Glyphs.volumeOff : Glyphs.volumeHigh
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

  // ---- media, clock and weather ----------------------------------------
  ColumnLayout {
    anchors.top: levels.bottom
    anchors.topMargin: page.gap
    anchors.left: parent.left
    anchors.right: shortcutGrid.left
    anchors.rightMargin: page.gap
    anchors.bottom: parent.bottom
    spacing: page.gap

    Rectangle {
      id: mediaCard
      Layout.fillWidth: true
      Layout.fillHeight: true
      Layout.preferredHeight: 5
      radius: page.curve
      color: page.host.surface
      border.width: Math.max(1, Style.space(1))
      border.color: page.host.hairline

      MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        Accessible.name: page.host.t("tab.media")
        onClicked: page.host.showTab("media")
      }

      RowLayout {
        anchors.fill: parent
        anchors.margins: Style.space(12)
        spacing: Style.space(page.narrow ? 9 : 12)

        Item {
          Layout.preferredWidth: Math.min(mediaCard.height - Style.space(24),
            page.narrow ? Math.max(Style.space(52), Math.round(mediaCard.width * 0.34)) : Style.space(104))
          Layout.preferredHeight: Layout.preferredWidth
          Layout.alignment: Qt.AlignVCenter

          RoundImage {
            anchors.fill: parent
            rounding: Math.max(8, page.curve - 2)
            source: page.host.artSource || page.host.shownWallpaper
            placeholderGlyph: Glyphs.music
            foreground: page.host.ink
            placeholderColor: page.host.surfaceRaised
          }
        }

        ColumnLayout {
          Layout.fillWidth: true
          Layout.minimumWidth: 0
          Layout.alignment: Qt.AlignVCenter
          spacing: Style.space(2)

          Label {
            Layout.fillWidth: true
            text: page.host.hasMedia ? (page.host.trackTitle || page.host.t("home.unknownTrack")) : page.host.t("home.nothingPlaying")
            font.bold: true
            font.pixelSize: page.narrow ? Style.font.body : Style.font.subtitle
            wrapMode: Text.Wrap
            maximumLineCount: 2
            elide: Text.ElideRight
          }

          Label {
            Layout.fillWidth: true
            visible: text !== ""
            text: page.host.trackArtist || page.host.activePlayerLabel
            color: page.host.dimInk
            font.pixelSize: Style.font.caption
          }

          RowLayout {
            Layout.alignment: Qt.AlignLeft
            Layout.topMargin: Style.space(page.narrow ? 2 : 3)
            visible: !!page.host.activePlayer
            spacing: Style.space(page.narrow ? 2 : 5)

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
              glyphColor: page.onAccent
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
        }
      }
    }

    Rectangle {
      id: clockCard
      Layout.fillWidth: true
      Layout.fillHeight: true
      Layout.preferredHeight: 4
      radius: page.curve
      color: page.host.surface
      border.width: Math.max(1, Style.space(1))
      border.color: page.host.hairline

      Button {
        id: clock
        width: parent.width * 0.62
        height: parent.height
        radius: page.curve
        background: "transparent"
        tooltipText: page.host.now.toLocaleDateString(page.host.formatLocale, page.host.t("home.dateFormat"))
        onClicked: page.host.showTab("time")

        Column {
          anchors.centerIn: parent
          spacing: Style.space(2)

          Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: page.host.now.toLocaleTimeString(page.host.formatLocale, "HH:mm")
            font.pixelSize: Math.min(Style.space(44), Math.floor(clock.width / 4))
            font.bold: true
            color: page.host.accent
          }

          Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: page.dateLabel
            font.pixelSize: Style.font.caption
            color: page.host.dimInk
          }
        }
      }

      Rectangle {
        x: clock.width
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height * 0.46
        width: Math.max(1, Style.space(1))
        color: Util.alpha(page.host.ink, 0.12)
      }

      Button {
        anchors.left: clock.right
        anchors.right: parent.right
        height: parent.height
        radius: page.curve
        background: "transparent"
        tooltipText: page.weatherDetail
        onClicked: page.host.showTab("weather")

        Column {
          anchors.centerIn: parent
          width: parent.width
          spacing: Style.space(4)

          Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Style.space(38)
            height: width
            radius: width / 2
            color: Util.alpha(page.host.accent, 0.16)

            Label {
              anchors.centerIn: parent
              text: Glyphs.weather
              font.pixelSize: Math.round(parent.width * 0.5)
              color: page.host.accent
            }
          }

          Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: page.temperature || page.host.t("tab.weather")
            font.pixelSize: Style.font.caption
            font.bold: true
          }
        }
      }
    }
  }

  // ---- quick controls ---------------------------------------------------
  Grid {
    id: shortcutGrid
    anchors.top: levels.bottom
    anchors.topMargin: page.gap
    anchors.bottom: parent.bottom
    anchors.right: parent.right
    readonly property int count: host.shortcutIds.length
    columns: Math.ceil(count / 4)
    readonly property int lines: Math.ceil(count / columns)
    spacing: Style.space(8)
    width: Math.round(page.width * columns * (page.narrow ? 0.185 : 0.165))

    Repeater {
      model: host.shortcutIds

      delegate: Item {
        id: tile
        required property string modelData
        required property int index
        readonly property string targetTab: host.shortcutPage(modelData)
        readonly property bool lit: host.shortcutLit(modelData)
        readonly property string title: host.shortcutLabel(modelData)
        readonly property bool hasDetail: ["wifi", "bluetooth", "audio", "media"].indexOf(modelData) >= 0
          && host.tabIds.indexOf(targetTab) >= 0
        width: (shortcutGrid.width - shortcutGrid.spacing * (shortcutGrid.columns - 1)) / shortcutGrid.columns
        height: (shortcutGrid.height - shortcutGrid.spacing * (shortcutGrid.lines - 1)) / shortcutGrid.lines

        Rectangle {
          anchors.fill: parent
          radius: page.curve
          color: tile.lit ? Util.alpha(page.host.accent, 0.14)
            : tileHover.hovered ? page.host.surfaceRaised
            : page.host.surface
          border.width: Math.max(1, Style.space(1))
          border.color: tile.lit ? page.host.accentLine : page.host.hairline

          Behavior on color { ColorAnimation { duration: Style.duration(120) } }

          Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: "transparent"
            visible: page.host.shortcutCursor === tile.index
            border.width: Math.max(2, Style.space(2))
            border.color: page.host.accent
          }

          MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            Accessible.name: tile.title
            onClicked: function(button) {
              page.host.shortcutCursor = tile.index
              page.host.activateShortcut(tile.modelData, button.button === Qt.RightButton)
            }
          }

          Column {
            anchors.centerIn: parent
            width: parent.width - Style.space(8)
            spacing: Style.space(4)

            Rectangle {
              anchors.horizontalCenter: parent.horizontalCenter
              width: Style.space(28)
              height: width
              radius: Math.max(6, page.curve - 6)
              color: Util.alpha(page.host.accent, tile.lit ? 0.22 : 0.13)

              Label {
                anchors.centerIn: parent
                text: page.host.shortcutGlyph(tile.modelData)
                color: page.host.accent
                font.pixelSize: Style.font.title
              }
            }

            Label {
              visible: page.host.showShortcutLabels
              width: parent.width
              horizontalAlignment: Text.AlignHCenter
              text: tile.modelData === "dnd" ? page.host.t("home.dnd")
                : tile.modelData === "power" ? page.host.t("shortcut.power") : tile.title
              font.pixelSize: page.narrow ? Style.font.caption : Style.font.body
              font.bold: tile.lit
              minimumPixelSize: page.narrow ? 8 : Style.space(9)
              fontSizeMode: Text.HorizontalFit
              color: page.host.ink
            }
          }

          RoundButton {
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.margins: Style.space(3)
            visible: tile.hasDetail
            quiet: true
            size: Style.space(23)
            glyph: Glyphs.chevronRight
            foreground: page.host.dimInk
            tooltipText: page.host.t("tab." + tile.targetTab)
            Accessible.name: tooltipText
            onClicked: {
              page.host.shortcutCursor = tile.index
              page.host.activateShortcut(tile.modelData, true)
            }
            onRightClicked: {
              page.host.shortcutCursor = tile.index
              page.host.activateShortcut(tile.modelData, true)
            }
          }
        }

        HoverHandler { id: tileHover }
      }
    }
  }
}
