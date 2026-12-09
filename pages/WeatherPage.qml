import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// Omarchy's weather summary, with the full forecast one button away in the
// shell's own weather panel.
Item {
  id: page
  property var host: null

  PageScroll {
    anchors.fill: parent
    spacing: Style.space(10)

    PageHeader {
      width: parent.width
      glyph: Glyphs.weather
      title: host.t("tab.weather")
      detail: host.weatherLine
    }

    CardSurface {
      width: parent.width
      padding: Style.space(14)
      contentSpacing: Style.space(8)

      Row {
        width: parent.width
        spacing: Style.space(12)

        Text {
          textFormat: Text.PlainText
          text: Glyphs.weather
          color: host.accent
          font.family: Style.font.family
          font.pixelSize: Style.space(52)
          anchors.verticalCenter: parent.verticalCenter
        }

        Column {
          width: Math.max(0, parent.width - Style.space(52) - parent.spacing)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(3)

          Text {
            textFormat: Text.PlainText
            width: parent.width
            text: host.weatherLine !== "" ? host.weatherLine : host.t("weather.unavailable")
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.subtitle
            font.bold: true
            wrapMode: Text.WordWrap
          }

          Text {
            textFormat: Text.PlainText
            width: parent.width
            text: host.t("weather.source")
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            wrapMode: Text.WordWrap
          }
        }
      }

      Row {
        width: parent.width
        spacing: Style.space(8)

        Button {
          width: (parent.width - parent.spacing) / 2
          text: host.t("weather.refresh")
          iconText: Glyphs.refresh
          foreground: host.ink
          bordered: true
          onClicked: host.refreshWeather()
        }

        Button {
          width: (parent.width - parent.spacing) / 2
          text: host.t("weather.open")
          iconText: Glyphs.openExternal
          foreground: host.ink
          bordered: true
          onClicked: host.openBuiltin("omarchy.weather")
        }
      }
    }
  }
}
