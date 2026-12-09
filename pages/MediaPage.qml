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

  PageScroll {
    anchors.fill: parent
    spacing: Style.space(10)

    PageHeader {
      width: parent.width
      glyph: Glyphs.music
      title: host.t("tab.media")
      detail: host.activePlayerLabel !== "" ? host.activePlayerLabel : host.t("media.noPlayers")
    }

    CardSurface {
      width: parent.width
      padding: Style.space(12)
      contentSpacing: Style.space(8)

      Rectangle {
        width: parent.width
        height: Style.space(188)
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
            enabled: host.hasMedia
            onClicked: host.mediaAction("previous")
          }

          Button {
            iconText: host.mediaPlaying ? Glyphs.pause : Glyphs.play
            iconSize: Style.font.display
            tooltipText: host.t(host.mediaPlaying ? "media.pause" : "media.play")
            foreground: host.ink
            selected: host.mediaPlaying
            bordered: true
            enabled: host.hasMedia
            onClicked: host.mediaAction("playPause")
          }

          Button {
            iconText: Glyphs.next
            iconSize: Style.font.iconLarge
            tooltipText: host.t("media.next")
            foreground: host.ink
            enabled: host.hasMedia
            onClicked: host.mediaAction("next")
          }
        }
      }
    }

    Text {
      width: parent.width
      visible: host.playerRows.length > 0
      textFormat: Text.PlainText
      text: host.t("media.players")
      color: host.dimInk
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
      font.bold: true
      font.letterSpacing: 1.1
    }

    Repeater {
      model: host.playerRows

      delegate: ListRow {
        required property var modelData
        width: parent.width
        foreground: host.ink
        glyph: Glyphs.music
        title: modelData.label
        subtitle: modelData.playing ? host.t("media.playing") : host.t("media.idle")
        active: modelData.active
        trailingGlyph: modelData.playing ? Glyphs.pause : ""
        onClicked: host.selectMediaPlayer(modelData.key)
      }
    }

    EmptyState {
      width: parent.width
      visible: host.playerRows.length === 0
      foreground: host.ink
      glyph: Glyphs.musicNote
      title: host.t("media.noPlayers")
      detail: host.t("media.noPlayersHint")
    }
  }
}
