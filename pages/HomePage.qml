import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// The landing view: who is signed in, what is playing, the clock and weather,
// the two sliders people reach for most, and the shortcut grid.
Item {
  id: page
  property var host: null

  PageScroll {
    anchors.fill: parent
    spacing: Style.space(10)

    // ---- identity and status -------------------------------------------
    CardSurface {
      width: parent.width
      padding: Style.space(12)

      Row {
        width: parent.width
        spacing: Style.space(12)

        Rectangle {
          width: Style.space(46)
          height: width
          radius: Style.cornerRadius
          color: Util.alpha(host.ink, 0.08)
          border.width: Math.max(1, Style.space(1))
          border.color: Util.alpha(host.accent, 0.45)
          clip: true
          anchors.verticalCenter: parent.verticalCenter

          Image {
            id: avatar
            anchors.fill: parent
            source: host.avatarSource
            visible: status === Image.Ready
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
          }

          Text {
            anchors.centerIn: parent
            visible: avatar.status !== Image.Ready
            textFormat: Text.PlainText
            text: host.userInitial
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.heading
            font.bold: true
          }
        }

        Column {
          width: Math.max(0, parent.width - Style.space(46) - sessionButton.width - parent.spacing * 2)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(3)

          Text {
            textFormat: Text.PlainText
            width: parent.width
            text: host.userName
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.subtitle
            font.bold: true
            elide: Text.ElideRight
          }

          Text {
            textFormat: Text.PlainText
            width: parent.width
            text: host.hostName
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            elide: Text.ElideRight
          }

          Row {
            spacing: Style.space(4)

            Pill {
              foreground: host.ink
              glyph: host.wifiOn ? Glyphs.wifi : Glyphs.wifiOff
              text: host.wifiOn ? (host.wifiSsid !== "" ? host.wifiSsid.substring(0, 18) : host.t("network.connected")) : host.t("network.off")
              active: host.wifiOn
            }

            Pill {
              visible: host.batteryPresent
              foreground: host.ink
              glyph: host.batteryGlyph()
              text: host.batteryPercent < 0 ? "" : Commons.I18n.formatNumber(host.batteryPercent) + "%"
              active: !host.onBattery
            }
          }
        }

        Button {
          id: sessionButton
          anchors.verticalCenter: parent.verticalCenter
          iconText: Glyphs.logout
          tooltipText: host.t("profile.session")
          foreground: host.ink
          onClicked: host.showTab("session")
        }
      }
    }

    // ---- media ----------------------------------------------------------
    CardSurface {
      width: parent.width
      padding: Style.space(10)

      Row {
        width: parent.width
        spacing: Style.space(10)

        Rectangle {
          width: Style.space(46)
          height: width
          radius: Style.cornerRadius
          color: Util.alpha(host.ink, 0.08)
          clip: true
          anchors.verticalCenter: parent.verticalCenter

          Image {
            anchors.fill: parent
            visible: host.artSource !== ""
            source: host.artSource
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: false
          }

          Text {
            anchors.centerIn: parent
            visible: host.artSource === ""
            textFormat: Text.PlainText
            text: Glyphs.music
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.iconLarge
          }
        }

        Column {
          width: Math.max(0, parent.width - Style.space(46) - mediaControls.width - parent.spacing * 2)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(2)

          Text {
            textFormat: Text.PlainText
            width: parent.width
            text: host.hasMedia ? (host.trackTitle !== "" ? host.trackTitle : host.t("home.unknownTrack")) : host.t("home.nothingPlaying")
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.subtitle
            font.bold: true
            elide: Text.ElideRight
          }

          Text {
            textFormat: Text.PlainText
            width: parent.width
            visible: text !== ""
            text: host.trackArtist
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            elide: Text.ElideRight
          }
        }

        Row {
          id: mediaControls
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(2)

          Button {
            iconText: Glyphs.previous
            tooltipText: host.t("media.previous")
            foreground: host.ink
            enabled: host.hasMedia
            onClicked: host.mediaAction("previous")
          }
          Button {
            iconText: host.mediaPlaying ? Glyphs.pause : Glyphs.play
            tooltipText: host.t(host.mediaPlaying ? "media.pause" : "media.play")
            foreground: host.ink
            selected: host.mediaPlaying
            enabled: host.hasMedia
            onClicked: host.mediaAction("playPause")
          }
          Button {
            iconText: Glyphs.next
            tooltipText: host.t("media.next")
            foreground: host.ink
            enabled: host.hasMedia
            onClicked: host.mediaAction("next")
          }
        }
      }
    }

    // ---- clock and weather ---------------------------------------------
    CardSurface {
      width: parent.width
      padding: Style.space(12)
      interactive: true
      onClicked: host.showTab("time")

      Row {
        width: parent.width
        spacing: Style.space(10)

        Column {
          width: Math.max(0, parent.width - weatherGlyph.width - parent.spacing * 2)
          spacing: Style.space(2)

          Text {
            textFormat: Text.PlainText
            text: host.now.toLocaleTimeString(host.formatLocale, "HH:mm")
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.space(34)
            font.bold: true
          }

          Text {
            textFormat: Text.PlainText
            width: parent.width
            text: host.now.toLocaleDateString(host.formatLocale, host.t("home.dateFormat"))
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.subtitle
            elide: Text.ElideRight
          }

          Text {
            textFormat: Text.PlainText
            width: parent.width
            text: host.weatherLine !== "" ? host.weatherLine : host.t("weather.unavailable")
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            elide: Text.ElideRight
          }
        }

        Text {
          id: weatherGlyph
          textFormat: Text.PlainText
          text: Glyphs.weather
          color: Util.alpha(host.ink, 0.28)
          font.family: Style.font.family
          font.pixelSize: Style.space(40)
          anchors.verticalCenter: parent.verticalCenter
        }
      }
    }

    // ---- the two everyday sliders --------------------------------------
    Row {
      width: parent.width
      spacing: Style.space(8)

      CardSurface {
        width: host.brightnessAvailable ? (parent.width - parent.spacing) / 2 : parent.width
        padding: Style.space(10)

        Item {
          width: parent.width
          height: Math.max(outputGlyph.implicitHeight, outputLabel.implicitHeight, outputValue.implicitHeight)

          Text {
            id: outputGlyph
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: host.outputMuted ? Glyphs.volumeOff : Glyphs.volumeHigh
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.title
          }

          Text {
            id: outputLabel
            anchors.left: outputGlyph.right
            anchors.leftMargin: Style.space(6)
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: host.t("audio.output")
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }

          Text {
            id: outputValue
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: host.outputPercent < 0 ? "--" : Commons.I18n.formatNumber(host.outputPercent) + "%"
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            font.bold: true
          }
        }

        PanelSlider {
          bar: host.bar
          width: parent.width
          minimum: 0
          maximum: 1
          step: 0.05
          value: host.outputPercent < 0 ? 0 : host.outputPercent / 100
          opacity: host.outputMuted ? 0.5 : 1
          onMoved: function(v) { host.setOutputVolume(v) }
          onRightClicked: host.toggleMute()
        }
      }

      CardSurface {
        visible: host.brightnessAvailable
        width: (parent.width - parent.spacing) / 2
        padding: Style.space(10)

        Item {
          width: parent.width
          height: Math.max(brightGlyph.implicitHeight, brightLabel.implicitHeight, brightValue.implicitHeight)

          Text {
            id: brightGlyph
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: Glyphs.brightness
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.title
          }

          Text {
            id: brightLabel
            anchors.left: brightGlyph.right
            anchors.leftMargin: Style.space(6)
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: host.t("monitor.brightness")
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }

          Text {
            id: brightValue
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: Commons.I18n.formatNumber(host.brightnessPercent) + "%"
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            font.bold: true
          }
        }

        PanelSlider {
          bar: host.bar
          width: parent.width
          minimum: 1
          maximum: 100
          step: 1
          integer: true
          value: host.brightnessPercent
          onMoved: function(v) { host.previewBrightness(v) }
          onReleased: function(v) { host.commitBrightness(v) }
        }
      }
    }

    // ---- shortcuts ------------------------------------------------------
    Grid {
      id: shortcutGrid
      width: parent.width
      columns: 6
      columnSpacing: Style.space(8)
      rowSpacing: Style.space(8)

      Repeater {
        model: host.shortcutIds

        delegate: Rectangle {
          required property string modelData
          required property int index

          readonly property bool lit: host.shortcutLit(modelData)
          readonly property bool keyed: host.tab === "home" && host.shortcutCursor === index

          width: Math.floor((shortcutGrid.width - shortcutGrid.columnSpacing * 5) / 6)
          height: host.showShortcutLabels ? Style.space(56) : Style.space(44)
          radius: Style.cornerRadius
          color: lit ? host.litFill : (hover.hovered ? host.cardHover : host.cardFill)
          border.width: Math.max(1, Style.space(1))
          border.color: keyed || lit ? host.accent : host.cardLine

          Behavior on color { ColorAnimation { duration: Style.duration(100) } }

          Column {
            anchors.centerIn: parent
            width: parent.width - Style.space(6)
            spacing: Style.space(3)

            Text {
              anchors.horizontalCenter: parent.horizontalCenter
              textFormat: Text.PlainText
              text: host.shortcutGlyph(modelData)
              color: parent.parent.lit ? host.accent : host.ink
              font.family: Style.font.family
              font.pixelSize: host.showShortcutLabels ? Style.font.iconLarge : Style.font.iconLarge + Style.space(4)
            }

            Text {
              width: parent.width
              visible: host.showShortcutLabels
              horizontalAlignment: Text.AlignHCenter
              textFormat: Text.PlainText
              text: host.shortcutLabel(modelData)
              color: host.ink
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              elide: Text.ElideRight
            }
          }

          HoverHandler { id: hover }

          MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onClicked: function(mouse) {
              host.shortcutCursor = index
              host.activateShortcut(modelData, mouse.button === Qt.RightButton)
            }
          }
        }
      }
    }
  }
}
