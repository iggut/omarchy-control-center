import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// Omarchy's weather summary, with the full forecast one action away in the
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
      glyph: host.weatherGlyph
      title: host.t("tab.weather")
      detail: host.now.toLocaleDateString(host.formatLocale, host.t("home.dateFormat"))
    }

    CardSurface {
      width: parent.width
      padding: Style.space(20)
      contentSpacing: Style.space(16)

      Item {
        width: parent.width
        height: Math.max(weatherSummary.implicitHeight, page.height - Style.space(196))

        Column {
          id: weatherSummary
          width: parent.width
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(12)

          Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Style.space(84)
            height: width
            radius: width / 2
            color: Util.alpha(host.accent, 0.14)
            border.width: Math.max(1, Style.space(1))
            border.color: Util.alpha(host.accent, 0.24)

            Text {
              anchors.centerIn: parent
              textFormat: Text.PlainText
              text: host.weatherGlyph
              color: host.accent
              font.family: Style.font.family
              font.pixelSize: Style.space(40)
            }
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

        ActionRow {
          width: (parent.width - parent.spacing) / 2
          foreground: host.ink
          glyph: Glyphs.refresh
          text: host.t("weather.refresh")
          enabled: !host.weatherLoading
          onClicked: host.refreshWeather()
        }

        ActionRow {
          width: (parent.width - parent.spacing) / 2
          foreground: host.ink
          glyph: Glyphs.openExternal
          text: host.t("weather.open")
          onClicked: host.openBuiltin("omarchy.weather")
        }
      }
    }
  }
}
