import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// The clock, the full month grid with ISO week numbers, and a selected-day
// readout. Today is marked; stepping months changes only what is shown.
Item {
  id: page
  property var host: null

  implicitHeight: scroll.contentHeight

  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: Style.space(7)

    PageHeader {
      width: parent.width
      glyph: Glyphs.clock
      title: host.t("tab.time")
      detail: host.now.toLocaleDateString(host.formatLocale, "dddd d MMMM yyyy")
    }

    CardSurface {
      width: parent.width
      padding: Style.space(12)

      Row {
        width: parent.width
        spacing: Style.space(10)

        Text {
          textFormat: Text.PlainText
          text: host.now.toLocaleTimeString(host.formatLocale, "HH:mm")
          color: host.ink
          font.family: Style.font.family
          font.pixelSize: Style.space(48)
          font.bold: true
        }

        Column {
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(2)

          Text {
            textFormat: Text.PlainText
            text: host.now.toLocaleDateString(host.formatLocale, host.t("home.dateFormat"))
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.subtitle
          }

          Text {
            textFormat: Text.PlainText
            text: host.t("calendar.week").arg(Commons.I18n.formatNumber(host.currentWeek))
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }
        }
      }
    }

    CardSurface {
      width: parent.width
      padding: Style.space(10)
      contentSpacing: Style.space(6)

      Item {
        width: parent.width
        height: Math.max(monthLabel.implicitHeight, monthButtons.height)

        Text {
          id: monthLabel
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: host.monthTitle
          color: host.ink
          font.family: Style.font.family
          font.pixelSize: Style.font.subtitle
          font.bold: true
        }

        Row {
          id: monthButtons
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(2)

          Button {
            iconText: Glyphs.chevronLeft
            tooltipText: host.t("calendar.previousMonth")
            foreground: host.ink
            onClicked: host.moveMonth(-1)
          }
          Button {
            text: host.t("calendar.today")
            foreground: host.ink
            onClicked: host.goToToday()
          }
          Button {
            iconText: Glyphs.chevronRight
            tooltipText: host.t("calendar.nextMonth")
            foreground: host.ink
            onClicked: host.moveMonth(1)
          }
        }
      }

      Row {
        width: parent.width
        spacing: 0

        Text {
          width: Style.space(28)
          horizontalAlignment: Text.AlignHCenter
          textFormat: Text.PlainText
          text: host.t("calendar.weekShort")
          color: host.dimInk
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
          font.bold: true
        }

        Repeater {
          model: host.calendarWeekdayIndices

          delegate: Text {
            required property int modelData
            width: (parent.width - Style.space(28)) / 7
            horizontalAlignment: Text.AlignHCenter
            textFormat: Text.PlainText
            text: host.formatLocale.dayName(modelData, Locale.NarrowFormat)
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            font.bold: true
          }
        }
      }

      Repeater {
        model: host.calendarWeeks

        delegate: Row {
          required property var modelData
          width: parent.width
          spacing: 0

          Text {
            width: Style.space(28)
            height: Style.space(24)
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            textFormat: Text.PlainText
            text: Commons.I18n.formatNumber(modelData.week)
            color: Util.alpha(host.ink, 0.4)
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }

          Repeater {
            model: modelData.days

            delegate: Rectangle {
              required property var modelData
              readonly property bool chosen: host.selectedDayKey === modelData.key
              width: (parent.width - Style.space(28)) / 7
              height: Style.space(24)
              radius: Style.cornerRadius
              color: modelData.today ? host.litFill
                : chosen ? host.cardHover
                : hover.hovered && modelData.inMonth ? host.cardFill
                : "transparent"
              border.width: modelData.today || chosen ? Math.max(1, Style.space(1)) : 0
              border.color: modelData.today ? host.accent : host.cardLine
              opacity: modelData.inMonth ? 1 : 0.35

              Text {
                anchors.centerIn: parent
                textFormat: Text.PlainText
                text: Commons.I18n.formatNumber(modelData.day)
                color: modelData.today ? host.accent : host.ink
                font.family: Style.font.family
                font.pixelSize: Style.font.bodySmall
                font.bold: modelData.today || chosen
              }

              HoverHandler { id: hover }

              MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: host.selectedDayKey = modelData.key
              }
            }
          }
        }
      }

      Text {
        width: parent.width
        textFormat: Text.PlainText
        text: host.selectedDayLabel
        color: host.dimInk
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        elide: Text.ElideRight
      }
    }

    Button {
      width: parent.width
      text: host.t("time.open")
      iconText: Glyphs.calendar
      foreground: host.ink
      bordered: true
      leftAlign: true
      onClicked: host.openBuiltin("omarchy.clock")
    }
  }
}
