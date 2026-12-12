import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// The full MPRIS view: large artwork, transport controls, and every player
// the media service can hand playback to.
Item {
  id: page
  property var host: null
  readonly property var player: visible && host && host.opened ? host.activePlayer : null
  readonly property real durationSeconds: player && player.positionSupported && player.lengthSupported
    && isFinite(player.length) && player.length > 0 ? player.length : 0
  readonly property real elapsedSeconds: {
    if (!durationSeconds) return 0
    // MPRIS emits position changes for seeks, not every second of playback.
    if (player.isPlaying) host.now.getTime()
    return Math.min(durationSeconds, Math.max(0, Number(player.position) || 0))
  }

  function timestamp(seconds) {
    var total = Math.floor(seconds)
    var minutes = Math.floor(total / 60)
    var remainder = total % 60
    return Commons.I18n.formatNumber(minutes) + ":" + (remainder < 10 ? Commons.I18n.formatNumber(0) : "") + Commons.I18n.formatNumber(remainder)
  }

  component TimeLabel: Text {
    textFormat: Text.PlainText
    color: page.host.dimInk
    font.family: Style.font.family
    font.pixelSize: Style.font.caption
  }

  implicitHeight: scroll.contentHeight

  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: Style.space(6)

    PageHeader {
      width: parent.width
      glyph: Glyphs.music
      title: host.t("tab.media")
      detail: host.activePlayerLabel !== "" ? host.activePlayerLabel : host.t("media.noPlayers")
    }

    CardSurface {
      visible: !!host.activePlayer
      width: parent.width
      padding: Style.space(9)
      contentSpacing: Style.space(5)

      Rectangle {
        width: parent.width
        height: Style.space(host.playerRows.length > 2 ? 80 : host.playerRows.length === 2 ? 112 : 154)
        radius: Style.cornerRadius
        color: Util.alpha(host.ink, 0.07)
        clip: true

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
          color: Util.alpha(host.ink, 0.3)
          font.family: Style.font.family
          font.pixelSize: Style.space(64)
        }
      }

      Text {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        textFormat: Text.PlainText
        text: host.hasMedia ? (host.trackTitle !== "" ? host.trackTitle : host.t("home.unknownTrack")) : host.t("home.nothingPlaying")
        color: host.ink
        font.family: Style.font.family
        font.pixelSize: Style.font.heading
        font.bold: true
        elide: Text.ElideRight
      }

      Text {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        visible: host.trackArtist !== ""
        textFormat: Text.PlainText
        text: host.trackArtist
        color: host.dimInk
        font.family: Style.font.family
        font.pixelSize: Style.font.subtitle
        elide: Text.ElideRight
      }

      Text {
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        visible: host.trackAlbum !== ""
        textFormat: Text.PlainText
        text: host.trackAlbum
        color: Util.alpha(host.ink, 0.5)
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        elide: Text.ElideRight
      }

      Item {
        width: parent.width
        visible: page.durationSeconds > 0
        height: Math.max(progress.implicitHeight, elapsed.implicitHeight)

        TimeLabel {
          id: elapsed
          anchors.verticalCenter: parent.verticalCenter
          text: page.timestamp(progress.dragging ? progress.liveValue : page.elapsedSeconds)
        }
        TimeLabel {
          id: durationLabel
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          text: page.timestamp(page.durationSeconds)
        }
        PanelSlider {
          id: progress
          property var sourcePlayer: null
          property var sourceTrack: null
          anchors.left: elapsed.right
          anchors.right: durationLabel.left
          anchors.margins: Style.space(10)
          anchors.verticalCenter: parent.verticalCenter
          bar: host.bar
          minimum: 0
          maximum: Math.max(0.001, page.durationSeconds)
          step: 5
          value: page.elapsedSeconds
          enabled: !!page.player && page.player.canSeek && page.durationSeconds > 0
          opacity: enabled ? 1 : 0.55
          trackColor: host.litFill
          fillColor: host.accent
          knobColor: host.accent
          Accessible.name: host.t("media.position")
          onDraggingChanged: if (dragging) {
            sourcePlayer = page.player
            sourceTrack = sourcePlayer ? sourcePlayer.uniqueId : null
          }
          onMoved: if (!dragging) {
            sourcePlayer = page.player
            sourceTrack = sourcePlayer ? sourcePlayer.uniqueId : null
          }
          onReleased: function(seconds) {
            if (enabled && sourcePlayer && sourcePlayer === page.player && sourceTrack === sourcePlayer.uniqueId && isFinite(seconds))
              sourcePlayer.position = Math.max(0, Math.min(seconds, page.durationSeconds))
            sourcePlayer = null
          }
        }
      }

      Item {
        width: parent.width
        height: transport.height

        Row {
          id: transport
          anchors.centerIn: parent
          spacing: Style.space(10)

          Button {
            iconText: Glyphs.previous
            iconSize: Style.font.iconLarge
            tooltipText: host.t("media.previous")
            foreground: host.ink
            enabled: host.mediaAvailable("previous")
            onClicked: host.mediaAction("previous")
          }

          Button {
            iconText: host.mediaPlaying ? Glyphs.pause : Glyphs.play
            iconSize: Style.font.display
            tooltipText: host.t(host.mediaPlaying ? "media.pause" : "media.play")
            foreground: host.ink
            selected: host.mediaPlaying
            bordered: true
            enabled: host.mediaAvailable("playPause")
            onClicked: host.mediaAction("playPause")
          }

          Button {
            iconText: Glyphs.next
            iconSize: Style.font.iconLarge
            tooltipText: host.t("media.next")
            foreground: host.ink
            enabled: host.mediaAvailable("next")
            onClicked: host.mediaAction("next")
          }
        }
      }
    }

    Item {
      width: parent.width
      visible: host.playerRows.length > 0
      height: Math.max(playersTitle.implicitHeight, automatic.implicitHeight)

      Text {
        id: playersTitle
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        text: host.t("media.players")
        color: host.dimInk
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        font.bold: true
      }

      Button {
        id: automatic
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        visible: host.playerRows.length > 1 || host.preferredPlayerKey !== ""
        text: host.t("media.auto")
        tooltipText: host.t("media.autoHint")
        selected: host.preferredPlayerKey === ""
        foreground: host.ink
        fontSize: Style.font.caption
        onClicked: host.selectMediaPlayer("")
      }
    }

    Repeater {
      model: pager.items

      delegate: ListRow {
        required property var modelData
        width: parent.width
        foreground: host.ink
        glyph: Glyphs.music
        title: modelData.label
        subtitle: modelData.playing ? host.t("media.playing") : host.t("media.idle")
        active: modelData.active
        trailingGlyph: modelData.active ? Glyphs.check : ""
        onClicked: host.selectMediaPlayer(modelData.key)
      }
    }

    PageStepper {
      id: pager
      host: page.host
      rows: page.host.playerRows
      capacity: 2
    }

    EmptyState {
      width: parent.width
      topPadding: Style.space(125)
      bottomPadding: Style.space(125)
      visible: host.playerRows.length === 0
      foreground: host.ink
      glyph: Glyphs.musicNote
      title: host.t("media.noPlayers")
      detail: host.t("media.noPlayersHint")
    }
  }
}
