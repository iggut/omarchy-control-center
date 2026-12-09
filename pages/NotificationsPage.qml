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

  PageScroll {
    anchors.fill: parent
    spacing: Style.space(10)

    PageHeader {
      width: parent.width
      glyph: host.dndOn ? Glyphs.bellOff : Glyphs.bell
      title: host.t("tab.notifications")
      detail: host.notificationRows.length > 0
        ? host.tn("notifications.count", host.notificationRows.length).arg(Commons.I18n.formatNumber(host.notificationRows.length))
        : host.t("notifications.empty")
    }

    Toggle {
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

      Button {
        width: (parent.width - parent.spacing) / 2
        text: host.t("notifications.replay")
        iconText: Glyphs.refresh
        foreground: host.ink
        bordered: true
        enabled: host.notificationRows.length > 0
        onClicked: host.replayNotifications()
      }

      Button {
        width: (parent.width - parent.spacing) / 2
        text: host.t("notifications.dismiss")
        iconText: Glyphs.close
        foreground: host.ink
        bordered: true
        onClicked: host.dismissNotifications()
      }
    }

    Button {
      width: parent.width
      text: host.t("notifications.test")
      iconText: Glyphs.bell
      foreground: host.ink
      bordered: true
      leftAlign: true
      onClicked: host.sendTestNotification()
    }

    Repeater {
      model: host.notificationRows

      delegate: CardSurface {
        required property var modelData
        width: parent.width
        padding: Style.space(10)
        contentSpacing: Style.space(3)

        Row {
          width: parent.width
          spacing: Style.space(8)

          Rectangle {
            width: Style.space(3)
            height: summary.implicitHeight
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
            text: host.relativeTime(modelData.ts)
            color: Util.alpha(host.ink, 0.45)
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
          wrapMode: Text.WordWrap
          maximumLineCount: 2
          elide: Text.ElideRight
        }

        Text {
          width: parent.width
          visible: text !== ""
          textFormat: Text.PlainText
          text: modelData.body
          color: host.dimInk
          font.family: Style.font.family
          font.pixelSize: Style.font.body
          wrapMode: Text.WordWrap
          maximumLineCount: 3
          elide: Text.ElideRight
        }
      }
    }

    EmptyState {
      width: parent.width
      visible: host.notificationRows.length === 0
      foreground: host.ink
      glyph: Glyphs.bellOutline
      title: host.t("notifications.empty")
      detail: host.t("notifications.emptyHint")
    }
  }
}
