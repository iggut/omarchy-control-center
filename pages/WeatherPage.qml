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

  implicitHeight: scroll.contentHeight

  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: Style.space(10)

    PageHeader {
      width: parent.width
      glyph: Glyphs.weather
      title: host.t("tab.weather")
      detail: host.now.toLocaleDateString(host.formatLocale, host.t("home.dateFormat"))
    }

    CardSurface {
      width: parent.width
      padding: Style.space(20)
      contentSpacing: Style.space(16)

      Item {
        width: parent.width
        height: Math.max(weatherSummary.implicitHeight, page.height - Style.space(152))
        Column {
          id: weatherSummary
          width: parent.width
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(14)

          Text {
            anchors.horizontalCenter: parent.horizontalCenter
            textFormat: Text.PlainText
            text: Glyphs.weather
            color: host.accent
            font.family: Style.font.family
            font.pixelSize: Style.space(76)
          }
          Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            textFormat: Text.PlainText
            text: host.weatherLine || host.t("weather.unavailable")
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.title
            font.bold: true
            wrapMode: Text.Wrap
          }
          Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            textFormat: Text.PlainText
            text: host.t("weather.source")
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            wrapMode: Text.Wrap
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
          enabled: !host.weatherLoading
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
