import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// Lock runs at once. Suspend, log out, restarting the shell, restarting the
// machine and shutting down arm on the first click and run on the second, and
// switching tabs clears the armed action.
Item {
  id: page
  property var host: null

  readonly property var actions: [
    { id: "lock", glyph: Glyphs.lock, title: host ? host.t("session.lock") : "", detail: host ? host.t("session.lockHint") : "", arm: false },
    { id: "shell", glyph: Glyphs.refresh, title: host ? host.t("session.shell") : "", detail: host ? host.t("session.confirmShell") : "", arm: true },
    { id: "suspend", glyph: Glyphs.sleep, title: host ? host.t("session.suspend") : "", detail: host ? host.t("session.confirmSuspend") : "", arm: true },
    { id: "logout", glyph: Glyphs.logout, title: host ? host.t("session.logout") : "", detail: host ? host.t("session.confirmLogout") : "", arm: true },
    { id: "reboot", glyph: Glyphs.restart, title: host ? host.t("session.reboot") : "", detail: host ? host.t("session.confirmReboot") : "", arm: true },
    { id: "shutdown", glyph: Glyphs.power, title: host ? host.t("session.shutdown") : "", detail: host ? host.t("session.confirmShutdown") : "", arm: true }
  ]

  implicitHeight: scroll.contentHeight

  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: Style.space(6)

    PageHeader {
      width: parent.width
      glyph: Glyphs.logout
      title: host.t("tab.session")
      detail: host.userName + " · " + host.hostName
    }

    CardSurface {
      width: parent.width
      padding: Style.space(12)
      contentSpacing: Style.space(8)

      Row {
        width: parent.width
        spacing: Style.space(12)

        Item {
          anchors.verticalCenter: parent.verticalCenter
          width: Style.space(48)
          height: width

          Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: Util.alpha(host.accent, 0.18)
            border.width: Math.max(1, Style.space(1))
            border.color: Util.alpha(host.accent, 0.34)

            Text {
              anchors.centerIn: parent
              textFormat: Text.PlainText
              text: host.userInitial
              color: host.accent
              font.family: Style.font.family
              font.pixelSize: Style.font.heading
              font.bold: true
            }
          }

          RoundImage {
            id: sessionAvatar
            anchors.fill: parent
            rounding: width / 2
            source: host.avatarSource
            placeholderColor: "transparent"
          }
        }

        Column {
          width: Math.max(0, parent.width - Style.space(48) - parent.spacing)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(2)

          Text {
            textFormat: Text.PlainText
            text: host.userName
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.subtitle
            font.bold: true
          }

          Text {
            textFormat: Text.PlainText
            text: host.hostName
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
          }
        }
      }
    }

    Repeater {
      model: actions

      delegate: ListRow {
        required property var modelData
        readonly property bool armed: host.armedAction === modelData.id
        width: parent.width
        foreground: host.ink
        glyph: modelData.glyph
        title: armed && modelData.arm
          ? host.t("session.confirmAction").arg(modelData.title)
          : modelData.title
        subtitle: armed ? modelData.detail : (modelData.arm ? host.t("session.needsConfirm") : host.t("session.runsNow"))
        active: armed
        trailingGlyph: armed ? Glyphs.chevronRight : ""
        onClicked: host.sessionAction(modelData.id)
      }
    }

    Text {
      width: parent.width
      topPadding: Style.space(2)
      textFormat: Text.PlainText
      text: host.t("session.hint")
      color: Util.alpha(host.ink, 0.45)
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
      wrapMode: Text.WordWrap
    }
  }
}
