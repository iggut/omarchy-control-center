import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// The full weather report: current conditions and live readings, today's
// hourly strip, and the five-day outlook. Data comes from wttr.in's j1
// report, extended with an Open-Meteo daily forecast for the extra days.
Item {
  id: page
  property var host: null

  readonly property var current: host && host.weatherCurrent ? host.weatherCurrent : ({})
  readonly property var today: host && host.weatherToday ? host.weatherToday : ({})
  readonly property var hourly: host && host.weatherHourly ? host.weatherHourly : []
  readonly property var days: host && host.weatherDays ? host.weatherDays : []
  readonly property bool hasData: !!(host && host.weatherHasData)
  readonly property bool imperial: !!(host && host.weatherImperial)

  readonly property string placeLine: {
    if (!host) return ""
    var place = String(host.weatherPlace || "")
    var updated = String(host.weatherUpdated || "")
    var parts = []
    if (place !== "") parts.push(place)
    if (updated !== "") parts.push(host.t("weather.updated").arg(updated))
    return parts.join(" · ")
  }

  implicitHeight: scroll.contentHeight

  function numberText(value, suffix, digits) {
    if (value === undefined || value === null || value === "" || isNaN(Number(value))) return "—"
    var factor = Math.pow(10, digits || 0)
    var rounded = Math.round(Number(value) * factor) / factor
    return Commons.I18n.formatNumber(rounded, digits || 0) + (suffix || "")
  }

  function percent(value) {
    if (value === undefined || value === null || value === "" || isNaN(Number(value))) return "—"
    return Commons.I18n.formatNumber(Math.round(Number(value)), 0) + "%"
  }

  function windText() {
    var dir = String(current.windDir || "")
    var speed = imperial ? current.windMiles : current.windKmph
    if (speed === undefined || speed === null || speed === "" || isNaN(Number(speed))) return "—"
    return (dir !== "" ? dir + " " : "") + Commons.I18n.formatNumber(Math.round(Number(speed)), 0)
      + (imperial ? " mph" : " km/h")
  }

  function uvText() {
    if (current.uv === undefined || current.uv === null || current.uv === "") return "—"
    return Commons.I18n.formatNumber(Math.round(Number(current.uv)), 0)
  }

  function precipText() {
    var value = imperial ? current.precipIn : current.precipMM
    if (value === undefined || value === null || value === "" || isNaN(Number(value))) return "—"
    return numberText(value, imperial ? " in" : " mm", imperial ? 2 : 1)
  }

  function visibilityText() {
    var value = imperial ? current.visibilityMi : current.visibilityKm
    if (value === undefined || value === null || value === "" || isNaN(Number(value))) return "—"
    return numberText(value, imperial ? " mi" : " km", 0)
  }

  function pressureText() {
    var value = imperial ? current.pressureIn : current.pressureHpa
    if (value === undefined || value === null || value === "" || isNaN(Number(value))) return "—"
    return numberText(value, imperial ? " inHg" : " hPa", imperial ? 2 : 0)
  }

  function feelsLine() {
    if (!host) return ""
    return host.t("weather.feelsLike").arg(host.weatherTemp(current.feelsC, current.feelsF))
  }

  function hourLabel(time) {
    var total = parseInt(String(time || "0"), 10)
    if (!isFinite(total)) total = 0
    var hour = Math.floor(total / 100) % 24
    var date = new Date(2000, 0, 1, hour, total % 100, 0)
    if (!host) return ""
    return date.toLocaleTimeString(host.formatLocale, "h AP")
  }

  function dayName(dateString) {
    var date = new Date(String(dateString || "") + "T12:00:00")
    if (isNaN(date.getTime()) || !host) return ""
    return date.toLocaleDateString(host.formatLocale, "ddd")
  }

  function dayDate(dateString) {
    var date = new Date(String(dateString || "") + "T12:00:00")
    if (isNaN(date.getTime()) || !host) return ""
    return date.toLocaleDateString(host.formatLocale, "MMM d")
  }

  function isNowSlot(time) {
    if (!host || !host.now) return false
    var total = parseInt(String(time || "0"), 10)
    if (!isFinite(total)) return false
    var slot = Math.floor(total / 100) * 60 + (total % 100)
    var now = host.now.getHours() * 60 + host.now.getMinutes()
    return now >= slot && now < slot + 180
  }

  component WeatherMetric: RowLayout {
    id: metric
    property string glyph: ""
    property string label: ""
    property string value: ""
    spacing: Style.space(7)

    Rectangle {
      Layout.alignment: Qt.AlignVCenter
      width: Style.space(26)
      height: width
      radius: Math.max(6, Style.cornerRadius - 6)
      color: Util.alpha(page.host.accent, 0.13)

      Text {
        anchors.centerIn: parent
        textFormat: Text.PlainText
        text: metric.glyph
        color: page.host.accent
        font.family: Style.font.family
        font.pixelSize: Style.font.bodySmall
      }
    }

    ColumnLayout {
      Layout.fillWidth: true
      Layout.alignment: Qt.AlignVCenter
      spacing: 0

      Text {
        Layout.fillWidth: true
        textFormat: Text.PlainText
        text: metric.label
        color: page.host.dimInk
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        elide: Text.ElideRight
      }

      Text {
        Layout.fillWidth: true
        textFormat: Text.PlainText
        text: metric.value
        color: page.host.ink
        font.family: Style.font.family
        font.pixelSize: Style.font.bodySmall
        font.bold: true
        elide: Text.ElideRight
      }
    }
  }

  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: Style.space(8)

    PageHeader {
      width: parent.width
      glyph: host.weatherGlyph
      title: host.t("tab.weather")
      detail: page.placeLine

      trailing: Component {
        Row {
          spacing: Style.space(6)

          RoundButton {
            size: Style.space(30)
            glyph: Glyphs.refresh
            foreground: host.ink
            enabled: !host.weatherLoading
            tooltipText: host.t("weather.refresh")
            Accessible.name: tooltipText
            onClicked: host.refreshWeather()
          }

          RoundButton {
            size: Style.space(30)
            glyph: Glyphs.openExternal
            foreground: host.ink
            tooltipText: host.t("weather.open")
            Accessible.name: tooltipText
            onClicked: host.openBuiltin("omarchy.weather")
          }
        }
      }
    }

    EmptyState {
      width: parent.width
      visible: !page.hasData
      topPadding: Style.space(62)
      bottomPadding: Style.space(62)
      foreground: host.ink
      glyph: host.weatherGlyph
      title: host.t(host.weatherLoading ? "weather.loading" : "weather.unavailable")
      detail: host.t("weather.source")
    }

    // ---- current conditions and readings --------------------------------
    Rectangle {
      width: parent.width
      height: Style.space(136)
      radius: Style.cornerRadius
      color: host.surface
      border.width: Math.max(1, Style.space(1))
      border.color: host.hairline
      visible: page.hasData

      Item {
        anchors.fill: parent
        anchors.margins: Style.space(12)

        Item {
          id: nowBlock
          anchors.left: parent.left
          anchors.top: parent.top
          anchors.bottom: parent.bottom
          width: Math.min(Style.space(236), Math.round(parent.width * 0.42))

          Row {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            spacing: Style.space(11)

            Rectangle {
              anchors.verticalCenter: parent.verticalCenter
              width: Style.space(58)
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
                font.pixelSize: Style.space(31)
              }
            }

            Column {
              anchors.verticalCenter: parent.verticalCenter
              width: Math.max(0, parent.width - Style.space(58) - parent.spacing)
              spacing: Style.space(1)

              Text {
                width: parent.width
                textFormat: Text.PlainText
                text: host.weatherTemp(page.current.tempC, page.current.tempF)
                color: host.ink
                font.family: Style.font.family
                font.pixelSize: Style.font.displayLarge
                font.bold: true
                elide: Text.ElideRight
              }

              Text {
                width: parent.width
                textFormat: Text.PlainText
                text: String(page.current.condition || "") || host.t("weather.unavailable")
                color: host.ink
                font.family: Style.font.family
                font.pixelSize: Style.font.subtitle
                font.bold: true
                elide: Text.ElideRight
              }

              Text {
                width: parent.width
                textFormat: Text.PlainText
                text: page.feelsLine()
                color: host.dimInk
                font.family: Style.font.family
                font.pixelSize: Style.font.caption
                elide: Text.ElideRight
              }
            }
          }
        }

        Rectangle {
          id: heroDivider
          anchors.left: nowBlock.right
          anchors.leftMargin: Style.space(10)
          anchors.top: parent.top
          anchors.bottom: parent.bottom
          anchors.topMargin: Style.space(3)
          anchors.bottomMargin: Style.space(3)
          width: Math.max(1, Style.space(1))
          color: host.hairline
        }

        GridLayout {
          anchors.left: heroDivider.right
          anchors.leftMargin: Style.space(14)
          anchors.right: parent.right
          anchors.top: parent.top
          anchors.bottom: parent.bottom
          columns: 2
          columnSpacing: Style.space(10)
          rowSpacing: Style.space(4)

          WeatherMetric {
            Layout.fillWidth: true
            Layout.fillHeight: true
            glyph: Glyphs.water
            label: host.t("weather.humidity")
            value: page.percent(page.current.humidity)
          }

          WeatherMetric {
            Layout.fillWidth: true
            Layout.fillHeight: true
            glyph: Glyphs.wind
            label: host.t("weather.wind")
            value: page.windText()
          }

          WeatherMetric {
            Layout.fillWidth: true
            Layout.fillHeight: true
            glyph: Glyphs.sunny
            label: host.t("weather.uv")
            value: page.uvText()
          }

          WeatherMetric {
            Layout.fillWidth: true
            Layout.fillHeight: true
            glyph: Glyphs.rainy
            label: host.t("weather.precip")
            value: page.precipText()
          }

          WeatherMetric {
            Layout.fillWidth: true
            Layout.fillHeight: true
            glyph: Glyphs.eye
            label: host.t("weather.visibility")
            value: page.visibilityText()
          }

          WeatherMetric {
            Layout.fillWidth: true
            Layout.fillHeight: true
            glyph: Glyphs.gauge
            label: host.t("weather.pressure")
            value: page.pressureText()
          }
        }
      }
    }

    // ---- hourly strip ----------------------------------------------------
    Rectangle {
      width: parent.width
      height: Style.space(100)
      radius: Style.cornerRadius
      color: host.surface
      border.width: Math.max(1, Style.space(1))
      border.color: host.hairline
      visible: page.hasData && page.hourly.length > 0

      Item {
        anchors.fill: parent
        anchors.margins: Style.space(10)

        Item {
          id: hourlyHead
          anchors.top: parent.top
          anchors.left: parent.left
          anchors.right: parent.right
          height: Style.space(14)

          Text {
            id: hourlyLabel
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: host.t("weather.hourly")
            color: Util.alpha(host.ink, 0.52)
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            font.bold: true
            font.letterSpacing: 1.0
          }

          Row {
            id: sunTimes
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Style.space(4)

            Text {
              textFormat: Text.PlainText
              text: host.t("weather.sunrise")
              color: host.dimInk
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
            }

            Text {
              textFormat: Text.PlainText
              text: String(page.today.sunrise || "—")
              color: host.ink
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              font.bold: true
            }

            Text {
              textFormat: Text.PlainText
              text: "·"
              color: host.faintInk
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
            }

            Text {
              textFormat: Text.PlainText
              text: host.t("weather.sunset")
              color: host.dimInk
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
            }

            Text {
              textFormat: Text.PlainText
              text: String(page.today.sunset || "—")
              color: host.ink
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              font.bold: true
            }
          }
        }

        Row {
          id: hourRow
          anchors.top: hourlyHead.bottom
          anchors.topMargin: Style.space(5)
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.bottom: parent.bottom
          spacing: Style.space(4)

          Repeater {
            model: page.hourly

            delegate: Item {
              id: hourCell
              required property var modelData
              required property int index
              width: (hourRow.width - hourRow.spacing * Math.max(0, page.hourly.length - 1)) / Math.max(1, page.hourly.length)
              height: hourRow.height
              readonly property bool currentSlot: page.isNowSlot(modelData.time)
              readonly property int chance: Number(modelData.chanceRain) || 0

              Rectangle {
                anchors.fill: parent
                radius: Math.max(6, Style.cornerRadius - 4)
                color: hourCell.currentSlot ? Util.alpha(host.accent, 0.12) : "transparent"
                border.width: hourCell.currentSlot ? Math.max(1, Style.space(1)) : 0
                border.color: Util.alpha(host.accent, 0.26)
              }

              Column {
                anchors.centerIn: parent
                spacing: 0

                Text {
                  anchors.horizontalCenter: parent.horizontalCenter
                  textFormat: Text.PlainText
                  text: page.hourLabel(hourCell.modelData.time)
                  color: hourCell.currentSlot ? host.accent : host.dimInk
                  font.family: Style.font.family
                  font.pixelSize: Style.font.caption
                  font.bold: hourCell.currentSlot
                }

                Text {
                  anchors.horizontalCenter: parent.horizontalCenter
                  textFormat: Text.PlainText
                  text: String(hourCell.modelData.glyph || "")
                  color: host.accent
                  font.family: Style.font.family
                  font.pixelSize: Style.font.heading
                }

                Text {
                  anchors.horizontalCenter: parent.horizontalCenter
                  textFormat: Text.PlainText
                  text: page.host.weatherTemp(hourCell.modelData.tempC, hourCell.modelData.tempF, false)
                  color: host.ink
                  font.family: Style.font.family
                  font.pixelSize: Style.font.bodySmall
                  font.bold: true
                }

                Text {
                  anchors.horizontalCenter: parent.horizontalCenter
                  textFormat: Text.PlainText
                  text: hourCell.chance > 0 ? page.percent(hourCell.chance) : " "
                  color: hourCell.chance >= 30 ? host.accent : host.dimInk
                  font.family: Style.font.family
                  font.pixelSize: Style.font.caption
                  height: Style.space(12)
                }
              }
            }
          }
        }
      }
    }

    // ---- five-day forecast ----------------------------------------------
    Rectangle {
      width: parent.width
      height: Style.space(154)
      radius: Style.cornerRadius
      color: host.surface
      border.width: Math.max(1, Style.space(1))
      border.color: host.hairline
      visible: page.hasData && page.days.length > 0

      Item {
        anchors.fill: parent
        anchors.margins: Style.space(10)

        Text {
          id: forecastTitle
          anchors.top: parent.top
          anchors.left: parent.left
          textFormat: Text.PlainText
          text: host.t("weather.forecast")
          color: Util.alpha(host.ink, 0.52)
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
          font.bold: true
          font.letterSpacing: 1.0
        }

        Row {
          id: dayRow
          anchors.top: forecastTitle.bottom
          anchors.topMargin: Style.space(7)
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.bottom: parent.bottom
          spacing: Style.space(6)

          Repeater {
            model: page.days

            delegate: Rectangle {
              id: dayCell
              required property var modelData
              required property int index
              width: (dayRow.width - dayRow.spacing * Math.max(0, page.days.length - 1)) / Math.max(1, page.days.length)
              height: dayRow.height
              radius: Math.max(8, Style.cornerRadius - 2)
              color: index === 0 ? Util.alpha(host.accent, 0.12) : Util.alpha(host.ink, 0.035)
              border.width: index === 0 ? Math.max(1, Style.space(1)) : 0
              border.color: host.accentLine
              readonly property int chance: Number(modelData.chanceRain) || 0
              readonly property real windNumber: {
                var value = Number(modelData.windKmph)
                if (modelData.windKmph === undefined || modelData.windKmph === null || modelData.windKmph === "" || !isFinite(value)) return NaN
                return page.imperial ? value * 0.621371 : value
              }

              Column {
                anchors.centerIn: parent
                width: Math.max(0, parent.width - Style.space(10))
                spacing: Style.space(1)

                Text {
                  anchors.horizontalCenter: parent.horizontalCenter
                  width: parent.width
                  horizontalAlignment: Text.AlignHCenter
                  textFormat: Text.PlainText
                  text: dayCell.index === 0 ? host.t("weather.today") : page.dayName(dayCell.modelData.date)
                  color: host.ink
                  font.family: Style.font.family
                  font.pixelSize: Style.font.body
                  font.bold: true
                  elide: Text.ElideRight
                }

                Text {
                  anchors.horizontalCenter: parent.horizontalCenter
                  textFormat: Text.PlainText
                  text: page.dayDate(dayCell.modelData.date)
                  color: host.dimInk
                  font.family: Style.font.family
                  font.pixelSize: Style.font.caption
                }

                Text {
                  anchors.horizontalCenter: parent.horizontalCenter
                  textFormat: Text.PlainText
                  text: String(dayCell.modelData.glyph || "")
                  color: host.accent
                  font.family: Style.font.family
                  font.pixelSize: Style.font.heading + Style.space(2)
                }

                Row {
                  anchors.horizontalCenter: parent.horizontalCenter
                  spacing: Style.space(3)

                  Text {
                    textFormat: Text.PlainText
                    text: page.host.weatherTemp(dayCell.modelData.maxC, dayCell.modelData.maxF, false)
                    color: host.ink
                    font.family: Style.font.family
                    font.pixelSize: Style.font.bodySmall
                    font.bold: true
                  }

                  Text {
                    textFormat: Text.PlainText
                    text: "/"
                    color: host.faintInk
                    font.family: Style.font.family
                    font.pixelSize: Style.font.caption
                  }

                  Text {
                    textFormat: Text.PlainText
                    text: page.host.weatherTemp(dayCell.modelData.minC, dayCell.modelData.minF, false)
                    color: host.dimInk
                    font.family: Style.font.family
                    font.pixelSize: Style.font.bodySmall
                  }
                }

                Row {
                  anchors.horizontalCenter: parent.horizontalCenter
                  spacing: Style.space(3)

                  Text {
                    textFormat: Text.PlainText
                    text: Glyphs.rainy
                    color: dayCell.chance >= 30 ? host.accent : host.faintInk
                    font.family: Style.font.family
                    font.pixelSize: Style.font.caption
                  }

                  Text {
                    textFormat: Text.PlainText
                    text: page.percent(dayCell.chance)
                    color: dayCell.chance >= 30 ? host.ink : host.dimInk
                    font.family: Style.font.family
                    font.pixelSize: Style.font.caption
                  }
                }

                Row {
                  anchors.horizontalCenter: parent.horizontalCenter
                  spacing: Style.space(3)

                  Text {
                    textFormat: Text.PlainText
                    text: Glyphs.wind
                    color: host.faintInk
                    font.family: Style.font.family
                    font.pixelSize: Style.font.caption
                  }

                  Text {
                    textFormat: Text.PlainText
                    text: isNaN(dayCell.windNumber)
                      ? "—"
                      : Commons.I18n.formatNumber(Math.round(dayCell.windNumber), 0) + (page.imperial ? " mph" : " km/h")
                    color: host.dimInk
                    font.family: Style.font.family
                    font.pixelSize: Style.font.caption
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
