import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// The current background and the two Omarchy actions that change it.
Item {
  id: page
  property var host: null

  implicitHeight: scroll.contentHeight

  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: Style.space(10)

    PageHeader {
      width: parent.width
      glyph: Glyphs.wallpaper
      title: host.t("tab.wallpaper")
      detail: host.themeName
    }

    CardSurface {
      width: parent.width
      padding: Style.space(10)
      contentSpacing: Style.space(8)

      Rectangle {
        width: parent.width
        height: Style.space(240)
        radius: Style.cornerRadius
        color: Util.alpha(host.ink, 0.07)
        clip: true

        Image {
          anchors.fill: parent
          source: host.shownWallpaper
          cache: false
          asynchronous: true
          fillMode: Image.PreserveAspectCrop
        }

        Text {
          anchors.centerIn: parent
          visible: host.shownWallpaper === ""
          textFormat: Text.PlainText
          text: Glyphs.image
          color: Util.alpha(host.ink, 0.3)
          font.family: Style.font.family
          font.pixelSize: Style.space(46)
        }
      }

      Item {
        width: parent.width
        height: Math.max(themeLabel.implicitHeight, themeValue.implicitHeight)

        Text {
          id: themeLabel
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: host.t("wallpaper.theme")
          color: host.dimInk
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
        }

        Text {
          id: themeValue
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: host.themeName !== "" ? host.themeName : host.t("wallpaper.current")
          color: host.ink
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
          font.bold: true
          elide: Text.ElideRight
          width: Math.max(0, parent.width - themeLabel.width - Style.space(12))
          horizontalAlignment: Text.AlignRight
        }
      }
    }

    Button {
      width: parent.width
      text: host.t("wallpaper.next")
      iconText: Glyphs.wallpaper
      foreground: host.ink
      bordered: true
      leftAlign: true
      onClicked: host.nextBackground()
    }

    Button {
      width: parent.width
      text: host.t("wallpaper.choose")
      iconText: Glyphs.image
      foreground: host.ink
      bordered: true
      leftAlign: true
      onClicked: host.chooseBackground()
    }

    Text {
      width: parent.width
      textFormat: Text.PlainText
      text: host.t("wallpaper.hint")
      color: Util.alpha(host.ink, 0.45)
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
      wrapMode: Text.WordWrap
    }
  }
}
