import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// Do Not Disturb and the notification history the shell's own daemon keeps.
Item {
  id: page
  property var host: null
  property bool urgentOnly: false
  property int expandedRow: -1
  readonly property var urgentRows: host ? host.notificationRows.filter(function(row) { return row.urgency >= 2 }) : []
  onUrgentRowsChanged: if (!urgentRows.length) urgentOnly = false
  onVisibleChanged: if (!visible) { urgentOnly = false; expandedRow = -1 }

  implicitHeight: scroll.contentHeight

  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: Style.space(6)

    PageHeader {
      width: parent.width
      glyph: host.dndOn ? Glyphs.bellOff : Glyphs.bell
      title: host.t("tab.notifications")
      detail: host.notificationRows.length > 0
        ? host.tn("notifications.count", host.notificationRows.length).arg(Commons.I18n.formatNumber(host.notificationRows.length))
        : host.t("notifications.empty")
    }

    Toggle {
      visible: page.expandedRow < 0
      width: parent.width
      foreground: host.ink
      label: host.t("notifications.dnd")
      description: host.dndOn ? host.t("dnd.on") : host.t("dnd.off")
      checked: host.dndOn
      onClicked: host.toggleDnd()
    }

    Row {
      width: parent.width
      spacing: Style.space(8)
      visible: page.expandedRow < 0

      Button {
        width: (parent.width - testButton.width - parent.spacing * 2) / 2
        text: host.t("notifications.replay")
        iconText: Glyphs.refresh
        foreground: host.ink
        bordered: true
        enabled: host.notificationRows.length > 0
        onClicked: host.replayNotifications()
      }

      Button {
        width: (parent.width - testButton.width - parent.spacing * 2) / 2
        text: host.t("notifications.dismiss")
        iconText: Glyphs.close
        foreground: host.ink
        bordered: true
        onClicked: host.dismissNotifications()
      }

      Button {
        id: testButton
        tooltipText: host.t("notifications.test")
        Accessible.name: tooltipText
        iconText: Glyphs.bell
        foreground: host.ink
        bordered: true
        onClicked: host.sendTestNotification()
      }
    }

    Row {
      width: parent.width
      spacing: Style.space(6)
      visible: page.expandedRow < 0 && page.urgentRows.length > 0 && page.urgentRows.length < host.notificationRows.length

      Button {
        text: host.t("notifications.all").arg(Commons.I18n.formatNumber(host.notificationRows.length))
        foreground: host.ink
        selected: !page.urgentOnly
        onClicked: page.urgentOnly = false
      }
      Button {
        text: host.t("notifications.urgent").arg(Commons.I18n.formatNumber(page.urgentRows.length))
        foreground: host.ink
        selected: page.urgentOnly
        onClicked: page.urgentOnly = true
      }
    }

    Repeater {
      model: pager.items

      delegate: CardSurface {
        id: notice
        required property var modelData
        required property int index
        readonly property bool expanded: page.expandedRow === index
        visible: page.expandedRow < 0 || expanded
        width: parent.width
        padding: Style.space(7)
        contentSpacing: Style.space(3)

        Row {
          width: parent.width
          spacing: Style.space(8)

          Rectangle {
            width: Style.space(3)
            height: appLabel.implicitHeight
            radius: width / 2
            color: modelData.urgency >= 2 ? host.urgent : host.accent
            opacity: 0.8
            anchors.verticalCenter: parent.verticalCenter
          }

          Text {
            id: appLabel
            textFormat: Text.PlainText
            text: modelData.app !== "" ? modelData.app : host.t("notifications.app")
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            font.bold: true
            elide: Text.ElideRight
            width: Math.max(0, parent.width - timeLabel.width - parent.spacing * 3)
          }

          Text {
            id: timeLabel
            textFormat: Text.PlainText
            text: modelData.ts > 0 && isFinite(modelData.ts) ? host.relativeTime(modelData.ts) : ""
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }
        }

        Text {
          id: summary
          width: parent.width
          textFormat: Text.PlainText
          text: modelData.summary
          color: host.ink
          font.family: Style.font.family
          font.pixelSize: Style.font.subtitle
          font.bold: true
          wrapMode: Text.Wrap
          maximumLineCount: notice.expanded ? 120 : 1
          elide: Text.ElideRight
        }

        Text {
          id: messageBody
          width: parent.width
          visible: text !== ""
          textFormat: Text.PlainText
          text: modelData.body
          color: host.dimInk
          font.family: Style.font.family
          font.pixelSize: Style.font.body
          wrapMode: Text.Wrap
          maximumLineCount: notice.expanded ? 240 : 1
          elide: Text.ElideRight
        }

        Button {
          visible: notice.expanded || summary.truncated || messageBody.truncated
          iconText: notice.expanded ? Glyphs.chevronUp : Glyphs.chevronDown
          text: host.t(notice.expanded ? "notifications.less" : "notifications.more")
          foreground: host.accent
          fontSize: Style.font.caption
          onClicked: page.expandedRow = notice.expanded ? -1 : notice.index
        }
      }
    }

    PageStepper {
      id: pager
      host: page.host
      rows: page.urgentOnly ? page.urgentRows : page.host.notificationRows
      capacity: 2
      onRowsChanged: { current = 0; page.expandedRow = -1 }
      onCurrentChanged: page.expandedRow = -1
    }

    EmptyState {
      width: parent.width
      topPadding: Style.space(68)
      bottomPadding: Style.space(68)
      visible: host.notificationRows.length === 0
      foreground: host.ink
      glyph: Glyphs.bellOutline
      title: host.t("notifications.empty")
      detail: host.t("notifications.emptyHint")
    }
  }
}
