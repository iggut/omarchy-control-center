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

  implicitHeight: scroll.contentHeight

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

  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: Style.space(13)

    CardSurface {
      width: parent.width
      padding: Style.space(12)

      RowLayout {
        width: parent.width
        spacing: Style.space(5)

        Rectangle {
          Layout.preferredWidth: Style.space(30)
          Layout.preferredHeight: width
          radius: width / 2
          color: host.litFill
          clip: true

          Image {
            id: avatar
            anchors.fill: parent
            source: host.avatarSource
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
          }

          Text {
            anchors.centerIn: parent
            visible: avatar.status !== Image.Ready
            textFormat: Text.PlainText
            text: host.userInitial
            color: host.accent
            font.family: Style.font.family
            font.pixelSize: Style.font.subtitle
            font.bold: true
          }
        }

        ColumnLayout {
          Layout.fillWidth: true
          Layout.minimumWidth: 0
          spacing: 0

          Text {
            Layout.fillWidth: true
            textFormat: Text.PlainText
            text: host.userName
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.body
            font.bold: true
            elide: Text.ElideRight
          }

          Text {
            Layout.fillWidth: true
            visible: text !== ""
            textFormat: Text.PlainText
            text: host.hostName
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            elide: Text.ElideRight
          }
        }

        HeaderButton {
          text: host.now.toLocaleTimeString(host.formatLocale, "HH:mm")
          tooltipText: host.now.toLocaleDateString(host.formatLocale, host.t("home.dateFormat"))
          fontSize: Style.font.subtitle
          onClicked: host.showTab("time")
        }

        Text {
          visible: page.width >= Style.space(455)
          textFormat: Text.PlainText
          text: page.dateLabel
          color: host.dimInk
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
        }

        HeaderButton {
          iconText: Glyphs.weather
          text: page.width >= Style.space(390) ? page.temperature : ""
          tooltipText: page.weatherDetail
          fontSize: Style.font.caption
          onClicked: host.showTab("weather")
        }

        HeaderButton {
          iconText: host.wifiGlyph(host.wifiSignal)
          tooltipText: page.wifiDetail
          foreground: host.wifiConnected ? host.ink : host.dimInk
          onClicked: host.showTab("network")
        }

        HeaderButton {
          visible: host.batteryPresent
          iconText: host.batteryGlyph()
          text: page.width >= Style.space(365) && host.batteryPercent >= 0
            ? Commons.I18n.formatNumber(host.batteryPercent) + "%" : ""
          tooltipText: host.batteryStateLabel
          fontSize: Style.font.caption
          foreground: host.ink
          onClicked: host.showTab("power")
        }

        HeaderButton {
          visible: host.sidebarStyle === "none"
          iconText: Glyphs.cog
          tooltipText: host.t("settings.open")
          onClicked: host.openSettings()
        }

        HeaderButton {
          iconText: Glyphs.logout
          tooltipText: host.t("profile.session")
          onClicked: host.showTab("session")
        }
      }
    }

    CardSurface {
      width: parent.width
      padding: Style.space(12)

      GridLayout {
        width: parent.width
        columns: page.width >= Style.space(410) && (host.brightnessAvailable || host.inputPercent >= 0) ? 2 : 1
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

    Grid {
      id: shortcutGrid
      width: parent.width
      readonly property int minTileWidth: Style.space(host.showShortcutLabels ? 108 : 47)
      columns: Math.max(1, Math.min(host.showShortcutLabels ? 4 : 6,
        Math.floor((width + columnSpacing) / (minTileWidth + columnSpacing))))
      columnSpacing: Style.space(6)
      rowSpacing: Style.space(6)

      Repeater {
        model: host.shortcutIds

        delegate: Item {
          id: tile
          required property string modelData
          required property int index

          width: (shortcutGrid.width - shortcutGrid.columnSpacing * (shortcutGrid.columns - 1)) / shortcutGrid.columns
          height: Style.space(host.showShortcutLabels ? (shortcutGrid.columns >= 4 ? 57 : 45) : 46)
          readonly property string targetTab: host.shortcutPage(modelData)
          readonly property bool split: host.showShortcutLabels && width >= Style.space(132)
            && ["wifi", "bluetooth", "audio", "media"].indexOf(modelData) >= 0
            && host.tabIds.indexOf(targetTab) >= 0

          Button {
            anchors.left: parent.left
            anchors.right: details.left
            anchors.rightMargin: tile.split ? Style.space(2) : 0
            height: parent.height
            Accessible.name: host.shortcutLabel(modelData)
            iconText: host.shortcutGlyph(modelData)
            text: host.showShortcutLabels ? host.shortcutLabel(modelData) : ""
            tooltipText: host.shortcutLabel(modelData)
            foreground: selected ? host.accent : host.ink
            background: host.cardFill
            selected: host.shortcutLit(modelData)
            hasCursor: host.tab === "home" && host.shortcutCursor === index
            bordered: true
            leftAlign: host.showShortcutLabels
            fontSize: Style.font.caption
            horizontalPadding: Style.space(9)
            verticalPadding: Style.space(3)
            onClicked: {
              host.shortcutCursor = index
              host.activateShortcut(modelData, false)
            }
            onRightClicked: {
              host.shortcutCursor = index
              host.activateShortcut(modelData, true)
            }
          }

          Button {
            id: details
            anchors.right: parent.right
            visible: tile.split
            width: visible ? Style.space(27) : 0
            height: parent.height
            horizontalPadding: 0
            iconText: Glyphs.chevronRight
            tooltipText: host.t("tab." + tile.targetTab)
            Accessible.name: tooltipText
            foreground: host.dimInk
            background: host.cardFill
            bordered: true
            onClicked: host.activateShortcut(tile.modelData, true)
            onRightClicked: host.activateShortcut(tile.modelData, true)
          }
        }
      }
    }

    CardSurface {
      width: parent.width
      padding: Style.space(12)

      RowLayout {
        width: parent.width
        spacing: Style.space(7)

        Rectangle {
          Layout.preferredWidth: Style.space(54)
          Layout.preferredHeight: width
          radius: Style.cornerRadius
          color: host.litFill
          clip: true

          Image {
            id: art
            anchors.fill: parent
            source: host.artSource
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
          }

          Text {
            anchors.centerIn: parent
            visible: art.status !== Image.Ready
            textFormat: Text.PlainText
            text: Glyphs.music
            color: host.accent
            font.family: Style.font.family
            font.pixelSize: Style.font.icon
          }
        }

        ColumnLayout {
          Layout.fillWidth: true
          Layout.minimumWidth: 0
          spacing: 0

          Text {
            Layout.fillWidth: true
            textFormat: Text.PlainText
            text: host.hasMedia ? host.trackTitle || host.t("home.unknownTrack") : host.t("home.nothingPlaying")
            color: host.hasMedia ? host.ink : host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.body
            font.bold: host.hasMedia
            elide: Text.ElideRight
          }

          Text {
            Layout.fillWidth: true
            visible: host.hasMedia && text !== ""
            textFormat: Text.PlainText
            text: host.trackArtist
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            elide: Text.ElideRight
          }
        }

        RowLayout {
          visible: !!host.activePlayer
          spacing: Style.space(2)

          HeaderButton {
            iconText: Glyphs.previous
            tooltipText: host.t("media.previous")
            enabled: host.mediaAvailable("previous")
            onClicked: host.mediaAction("previous")
          }

          HeaderButton {
            iconText: host.mediaPlaying ? Glyphs.pause : Glyphs.play
            tooltipText: host.t(host.mediaPlaying ? "media.pause" : "media.play")
            selected: host.mediaPlaying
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
}
