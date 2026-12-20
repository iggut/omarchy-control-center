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
    spacing: Style.space(8)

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
        spacing: Style.space(12)

        Text {
          textFormat: Text.PlainText
          text: host.now.toLocaleTimeString(host.formatLocale, "HH:mm")
          color: host.accent
          font.family: Style.font.family
          font.pixelSize: Style.space(46)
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
            font.bold: true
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
      contentSpacing: Style.space(4)

      Item {
        width: parent.width
        height: Style.space(26)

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
          spacing: Style.space(4)

          RoundButton {
            glyph: Glyphs.chevronLeft
            size: Style.space(24)
            foreground: host.ink
            tooltipText: host.t("calendar.previousMonth")
            onClicked: host.moveMonth(-1)
          }

          ChoiceButton {
            anchors.verticalCenter: parent.verticalCenter
            compact: true
            text: host.t("calendar.today")
            foreground: host.ink
            onClicked: host.goToToday()
          }

          RoundButton {
            glyph: Glyphs.chevronRight
            size: Style.space(24)
            foreground: host.ink
            tooltipText: host.t("calendar.nextMonth")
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
          color: host.faintInk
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
            color: host.faintInk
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
            color: Util.alpha(host.ink, 0.36)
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
              radius: Math.max(4, Style.cornerRadius - 8)
              color: modelData.today ? host.accentSoft
                : chosen ? host.surfaceRaised
                : hover.hovered && modelData.inMonth ? host.surface
                : "transparent"
              border.width: modelData.today ? Math.max(1, Style.space(1)) : 0
              border.color: Util.alpha(host.accent, 0.5)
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
        topPadding: Style.space(2)
        textFormat: Text.PlainText
        text: host.selectedDayLabel
        color: host.dimInk
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        elide: Text.ElideRight
      }
    }

    ActionRow {
      width: parent.width
      foreground: host.ink
      glyph: Glyphs.calendar
      text: host.t("time.open")
      onClicked: host.openBuiltin("omarchy.clock")
    }
  }
}
