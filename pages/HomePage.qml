import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../Glyphs.js" as Glyphs

Item {
  id: page
  property var host: null

  readonly property int gap: Style.space(10)
  readonly property int curve: Math.max(Style.cornerRadius, Style.space(14))
  readonly property bool narrow: width < Style.space(510)
  readonly property color surface: Util.alpha(host.ink, 0.065)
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

  component Photo: Image {
    id: photo
    property int rounding: page.curve
    asynchronous: true
    cache: false
    fillMode: Image.PreserveAspectCrop
    sourceSize.width: Math.round(width * 2)
    sourceSize.height: Math.round(height * 2)
    // Keep the layer item alive for the whole life of the image. Toggling it
    // with status creates or deletes a QQuickShaderEffectSource child while Qt
    // is walking the item tree for a devicePixelRatio change, which crashes the
    // shell when the panel window maps.
    layer.enabled: true
    layer.effect: MultiEffect {
      maskEnabled: true
      maskSource: matte
    }
    Rectangle {
      id: matte
      anchors.fill: parent
      radius: photo.rounding
      visible: false
      layer.enabled: true
    }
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
    foreground: page.host.ink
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

    spacing: Style.space(4)

    HeaderButton {
      iconText: level.glyph
      tooltipText: level.brightness ? level.label : level.label + " · " + page.host.t(level.muted ? "audio.unmute" : "audio.mute")
      Accessible.name: tooltipText
      foreground: level.percent < 0 || level.muted ? page.host.dimInk : page.host.accent
      onClicked: level.brightness ? page.host.showTab("monitor") : level.secondaryAction()
      onRightClicked: page.host.showTab(level.brightness ? "monitor" : "audio")
    }

    PanelSlider {
      Layout.fillWidth: true
      bar: page.host.bar
      enabled: level.percent >= 0
      opacity: level.percent < 0 || level.muted ? 0.55 : 1
      minimum: level.brightness ? 1 : 0
      maximum: level.brightness ? 100 : 1
      integer: level.brightness
      step: level.brightness ? 1 : 0.05
      value: level.brightness ? level.percent : Math.max(0, level.percent) / 100
      trackColor: Style.selectedFillFor(page.host.ink, page.host.accent)
      fillColor: page.host.accent
      knobColor: page.host.accent
      Accessible.name: level.label
      onMoved: function(value) { level.moved(value) }
      onReleased: function(value) { level.released(value) }
      onRightClicked: level.secondaryAction()
    }

    Text {
      Layout.minimumWidth: Style.space(46)
      horizontalAlignment: Text.AlignRight
      textFormat: Text.PlainText
      text: level.percent < 0 ? "—" : level.muted ? page.host.t("audio.muted") : Commons.I18n.formatNumber(level.percent) + "%"
      color: page.host.dimInk
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
    }
  }

  Rectangle {
    id: banner
    width: parent.width
    height: Style.space(96)
    radius: page.curve
    color: page.surface
    Photo {
      anchors.fill: parent
      source: host.shownWallpaper
    }
    Rectangle {
      anchors.fill: parent
      radius: parent.radius
      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: "#ce000000" }
        GradientStop { position: 0.48; color: "#a8000000" }
        GradientStop { position: 0.84; color: "#10000000" }
      }
    }
    Button {
      anchors.fill: parent
      radius: page.curve
      Accessible.name: host.t("tab.wallpaper")
      onClicked: host.showTab("wallpaper")
    }
    RowLayout {
      anchors.fill: parent
      anchors.margins: Style.space(14)
      spacing: Style.space(12)
      Rectangle {
        Layout.preferredWidth: Style.space(60)
        Layout.preferredHeight: width
        radius: width / 2
        color: host.accent
        Label {
          anchors.centerIn: parent
          visible: avatar.status !== Image.Ready
          text: host.userInitial
          color: page.onAccent
          font.pixelSize: Style.space(28)
          font.bold: true
        }
        Photo {
          id: avatar
          anchors.fill: parent
          anchors.margins: Style.space(2)
          rounding: width / 2
          source: host.avatarSource
        }
        Button {
          anchors.fill: parent
          radius: width / 2
          tooltipText: host.t("tab.system")
          onClicked: host.showTab("system")
        }
      }
      ColumnLayout {
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        spacing: Style.space(2)
        Label {
          Layout.fillWidth: true
          text: host.userName
          font.pixelSize: Style.space(22)
          font.bold: true
          color: "white"
        }
        Label {
          Layout.fillWidth: true
          text: host.hostName
          color: "white"
          font.pixelSize: Style.font.caption
        }
      }
      Rectangle {
        Layout.preferredWidth: actions.implicitWidth + Style.space(12)
        Layout.preferredHeight: Style.space(38)
        radius: height / 2
        color: "#b0000000"
        RowLayout {
          id: actions
          anchors.centerIn: parent
          spacing: Style.space(page.narrow ? 4 : 10)
          HeaderButton {
            iconText: host.wifiGlyph(host.wifiSignal)
            tooltipText: page.wifiDetail
            foreground: "white"
            onClicked: host.showTab("network")
          }

          HeaderButton {
            visible: host.batteryPresent
            iconText: host.batteryGlyph()
            text: page.width >= Style.space(365) && host.batteryPercent >= 0
              ? Commons.I18n.formatNumber(host.batteryPercent) + "%" : ""
            tooltipText: host.batteryStateLabel
            fontSize: Style.font.caption
            foreground: "white"
            onClicked: host.showTab("power")
          }

          HeaderButton {
            foreground: "white"
            iconText: Glyphs.cog
            tooltipText: host.t("settings.open")
            onClicked: host.openSettings()
          }

          HeaderButton {
            foreground: "white"
            iconText: Glyphs.logout
            tooltipText: host.t("profile.session")
            onClicked: host.showTab("session")
          }
        }
      }
    }
  }

  Rectangle {
    id: levels
    anchors.top: banner.bottom
    anchors.topMargin: page.gap
    width: parent.width
    height: Math.max(Style.space(48), levelGrid.implicitHeight + Style.space(8))
    radius: page.curve
    color: page.surface
    GridLayout {
      id: levelGrid
      anchors.centerIn: parent
      width: parent.width - Style.space(24)
      columns: (host.brightnessAvailable || host.inputPercent >= 0) ? 2 : 1
      columnSpacing: Style.space(14)
      rowSpacing: Style.space(3)

      LevelControl {
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        label: host.t("audio.output")
        glyph: host.outputMuted ? Glyphs.volumeOff : Glyphs.volumeHigh
        percent: host.outputPercent
        muted: host.outputMuted
        onMoved: function(value) { host.setOutputVolume(value) }
        onSecondaryAction: host.toggleMute()
      }

      LevelControl {
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        visible: !host.brightnessAvailable && host.inputPercent >= 0
        label: host.t("audio.input")
        glyph: host.inputMuted ? Glyphs.microphoneOff : Glyphs.microphone
        percent: host.inputPercent
        muted: host.inputMuted
        onMoved: function(value) { host.setInputVolume(value) }
        onSecondaryAction: host.toggleInputMute()
      }

      LevelControl {
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        visible: host.brightnessAvailable
        label: host.t("monitor.brightness")
        glyph: Glyphs.brightness
        percent: host.brightnessPercent
        brightness: true
        onMoved: function(value) { host.previewBrightness(value) }
        onReleased: function(value) { host.commitBrightness(value) }
      }
    }
  }

  ColumnLayout {
    anchors.top: levels.bottom
    anchors.topMargin: page.gap
    anchors.left: parent.left
    anchors.right: shortcutGrid.left
    anchors.rightMargin: page.gap
    anchors.bottom: parent.bottom
    spacing: page.gap

    Rectangle {
      Layout.fillWidth: true
      Layout.fillHeight: true
      Layout.preferredHeight: 5
      radius: page.curve
      color: page.surface
      Button {
        anchors.fill: parent
        radius: page.curve
        Accessible.name: host.t("tab.media")
        onClicked: host.showTab("media")
      }
      RowLayout {
        anchors.fill: parent
        anchors.margins: Style.space(page.narrow ? 10 : 14)
        spacing: Style.space(12)
        Rectangle {
          Layout.preferredWidth: Math.min(parent.height, parent.width * 0.38)
          Layout.preferredHeight: width
          radius: page.curve
          color: host.litFill
          Photo {
            id: art
            anchors.fill: parent
            source: host.artSource || host.shownWallpaper
          }
          Rectangle {
            anchors.fill: parent
            visible: !host.artSource || art.status !== Image.Ready
            color: "#80000000"
            radius: page.curve
            Label {
              anchors.centerIn: parent
              text: Glyphs.music
              color: "white"
              font.pixelSize: Style.space(32)
            }
          }
        }
        ColumnLayout {
          Layout.fillWidth: true
          Layout.minimumWidth: 0
          spacing: Style.space(4)
          Label {
            Layout.fillWidth: true
            text: host.hasMedia ? host.trackTitle || host.t("home.unknownTrack") : host.t("home.nothingPlaying")
            font.bold: true
            wrapMode: Text.Wrap
            maximumLineCount: 2
          }
          Label {
            Layout.fillWidth: true
            visible: text !== ""
            text: host.trackArtist || host.activePlayerLabel
            color: host.dimInk
            font.pixelSize: Style.font.caption
          }
          RowLayout {
            visible: !!host.activePlayer
            spacing: Style.space(page.narrow ? 2 : 8)

            HeaderButton {
              iconText: Glyphs.previous
              tooltipText: host.t("media.previous")
              enabled: host.mediaAvailable("previous")
              onClicked: host.mediaAction("previous")
            }

            HeaderButton {
              Layout.preferredWidth: Style.space(page.narrow ? 30 : 38)
              Layout.preferredHeight: Layout.preferredWidth
              iconSize: Style.space(page.narrow ? 16 : 21)
              iconText: host.mediaPlaying ? Glyphs.pause : Glyphs.play
              tooltipText: host.t(host.mediaPlaying ? "media.pause" : "media.play")
              background: host.litFill
              radius: height / 2
              enabled: host.mediaAvailable("playPause")
              onClicked: host.mediaAction("playPause")
            }

            HeaderButton {
              iconText: Glyphs.next
              tooltipText: host.t("media.next")
              enabled: host.mediaAvailable("next")
              onClicked: host.mediaAction("next")
            }
          }
        }
      }
    }

    Rectangle {
      Layout.fillWidth: true
      Layout.fillHeight: true
      Layout.preferredHeight: 4
      radius: page.curve
      color: page.surface
      Button {
        id: clock
        width: parent.width * 0.62
        height: parent.height
        radius: page.curve
        tooltipText: host.now.toLocaleDateString(host.formatLocale, host.t("home.dateFormat"))
        onClicked: host.showTab("time")
        Column {
          anchors.centerIn: parent
          Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: host.now.toLocaleTimeString(host.formatLocale, "HH:mm")
            font.pixelSize: Math.min(Style.space(46), Math.floor(clock.width / 3.9))
            font.bold: true
            color: host.accent
          }
          Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: page.dateLabel
          }
        }
      }
      Rectangle {
        x: clock.width
        anchors.verticalCenter: parent.verticalCenter
        height: parent.height * 0.5
        width: 1
        color: Util.alpha(host.ink, 0.16)
      }
      Button {
        anchors.left: clock.right
        anchors.right: parent.right
        height: parent.height
        radius: page.curve
        tooltipText: page.weatherDetail
        onClicked: host.showTab("weather")
        Column {
          anchors.centerIn: parent
          width: parent.width
          spacing: Style.space(4)
          Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Glyphs.weather
            font.pixelSize: Style.space(32)
            color: host.accent
          }
          Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: page.temperature || host.t("tab.weather")
            font.pixelSize: Style.font.caption
          }
        }
      }
    }
  }

  Grid {
    id: shortcutGrid
    anchors.top: levels.bottom
    anchors.topMargin: page.gap
    anchors.bottom: parent.bottom
    anchors.right: parent.right
    readonly property int count: host.shortcutIds.length
    columns: Math.ceil(count / 4)
    readonly property int lines: Math.ceil(count / columns)
    spacing: Style.space(6)
    width: Math.round(page.width * columns * (page.narrow ? 0.17 : 0.16))
    Repeater {
      model: host.shortcutIds
      delegate: Button {
        id: tile
        required property string modelData
        required property int index
        readonly property string targetTab: host.shortcutPage(modelData)
        readonly property bool lit: host.shortcutLit(modelData)
        readonly property string title: host.shortcutLabel(modelData)
        width: (shortcutGrid.width - shortcutGrid.spacing * (shortcutGrid.columns - 1)) / shortcutGrid.columns
        height: (shortcutGrid.height - shortcutGrid.spacing * (shortcutGrid.lines - 1)) / shortcutGrid.lines
        radius: page.curve
        background: page.surface
        foreground: host.ink
        Accessible.name: title
        tooltipText: title
        onClicked: {
          host.shortcutCursor = index
          host.activateShortcut(modelData, false)
        }
        onRightClicked: {
          host.shortcutCursor = index
          host.activateShortcut(modelData, true)
        }
        Rectangle {
          anchors.fill: parent
          radius: page.curve
          color: tile.lit ? host.accent : "transparent"
          opacity: tile.hot ? 0.84 : 1
          border.width: host.shortcutCursor === tile.index ? Style.space(2) : 0
          border.color: tile.lit ? page.onAccent : host.accent
          Behavior on color { ColorAnimation { duration: Style.duration(130) } }
        }
        Column {
          anchors.centerIn: parent
          width: parent.width - Style.space(4)
          spacing: Style.space(3)
          Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: host.shortcutGlyph(tile.modelData)
            color: tile.lit ? page.onAccent : host.accent
            font.pixelSize: Style.space(host.showShortcutLabels ? 23 : 30)
          }
          Label {
            visible: host.showShortcutLabels
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: tile.modelData === "dnd" ? host.t("home.dnd") : tile.modelData === "power" ? host.t("shortcut.power") : tile.title
            font.pixelSize: page.narrow ? Style.font.caption : Style.font.body
            minimumPixelSize: Style.space(9)
            fontSizeMode: Text.HorizontalFit
            color: tile.lit ? page.onAccent : host.ink
          }
        }
        Button {
          anchors.right: parent.right
          anchors.top: parent.top
          visible: ["wifi", "bluetooth", "audio", "media"].indexOf(tile.modelData) >= 0 && host.tabIds.indexOf(tile.targetTab) >= 0
          width: Style.space(24)
          height: width
          horizontalPadding: 0
          verticalPadding: 0
          iconText: Glyphs.chevronRight
          iconSize: Style.space(14)
          foreground: tile.lit ? page.onAccent : host.dimInk
          tooltipText: host.t("tab." + tile.targetTab)
          Accessible.name: tooltipText
          onClicked: host.activateShortcut(tile.modelData, true)
          onRightClicked: host.activateShortcut(tile.modelData, true)
        }
      }
    }
  }
}
