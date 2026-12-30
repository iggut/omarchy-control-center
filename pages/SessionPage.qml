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

  readonly property string confirmation: {
    for (var i = 0; i < actions.length; i++)
      if (actions[i].id === host.armedAction) return actions[i].detail
    return host.t("session.instructions")
  }
  component Label: Text {
    textFormat: Text.PlainText
    font.family: Style.font.family
    font.pixelSize: Style.font.body
    color: "white"
    elide: Text.ElideRight
  }

  implicitHeight: scroll.contentHeight

  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: Style.space(10)

    PageHeader {
      width: parent.width
      glyph: Glyphs.logout
      title: host.t("tab.session")
      detail: host.t("session.hint")
    }

    Item {
      width: parent.width
      height: Style.space(108)
      RoundImage {
        anchors.fill: parent
        source: visible ? page.host.wallpaperPoster : ""
      }
      Rectangle {
        anchors.fill: parent
        radius: Style.cornerRadius
        gradient: Gradient {
          orientation: Gradient.Horizontal
          GradientStop { position: 0; color: "#dc000000" }
          GradientStop { position: 0.54; color: "#99000000" }
          GradientStop { position: 1; color: "#20000000" }
        }
      }
      Rectangle {
        id: profile
        anchors.left: parent.left
        anchors.leftMargin: Style.space(18)
        anchors.verticalCenter: parent.verticalCenter
        width: Style.space(54)
        height: width
        radius: width / 2
        color: page.host.accent
        Label {
          anchors.centerIn: parent
          text: page.host.userInitial
          color: page.host.accentInk
          font.pixelSize: Style.font.display
          font.bold: true
        }
        RoundImage {
          anchors.fill: parent
          rounding: width / 2
          source: page.host.avatarSource
          placeholderColor: "transparent"
        }
      }
      Column {
        anchors.left: profile.right
        anchors.leftMargin: Style.space(14)
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width / 2
        spacing: Style.space(2)
        Label {
          width: parent.width
          text: page.host.userName
          font.pixelSize: Style.font.heading
          font.bold: true
        }
        Label {
          width: parent.width
          text: page.host.hostName
        }
      }
    }

    Grid {
      width: parent.width
      spacing: Style.space(8)
      columns: 2
      Repeater {
        model: page.actions
        delegate: Rectangle {
          id: action
          required property var modelData
          readonly property bool armed: page.host.armedAction === modelData.id
          readonly property color tint: ["logout", "reboot", "shutdown"].indexOf(modelData.id) >= 0 ? page.host.urgent : page.host.accent
          width: (parent.width - parent.spacing) / 2
          height: Style.space(64)
          radius: Style.cornerRadius
          color: armed ? Util.alpha(tint, 0.16) : hit.containsMouse ? page.host.surfaceRaised : page.host.surface
          border.color: armed ? tint : hit.containsMouse ? page.host.accentLine : page.host.hairline
          Label {
            id: symbol
            anchors.left: parent.left
            anchors.leftMargin: Style.space(12)
            anchors.verticalCenter: parent.verticalCenter
            width: Style.space(26)
            horizontalAlignment: Text.AlignHCenter
            text: action.modelData.glyph
            font.pixelSize: Style.font.iconLarge
            color: action.tint
          }
          Column {
            anchors.left: symbol.right
            anchors.leftMargin: Style.space(10)
            anchors.right: parent.right
            anchors.rightMargin: Style.space(6)
            anchors.verticalCenter: parent.verticalCenter
            spacing: Style.space(2)
            Label {
              width: parent.width
              text: action.modelData.title
              color: page.host.ink
              font.bold: true
            }
            Label {
              width: parent.width
              text: action.armed ? page.host.t("session.again")
                : page.host.t("session.note." + action.modelData.id)
              color: action.armed ? action.tint : page.host.dimInk
              font.pixelSize: Style.font.bodySmall
            }
          }
          MouseArea {
            id: hit
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            Accessible.role: Accessible.Button
            Accessible.name: action.armed ? page.host.t("session.confirmAction").arg(action.modelData.title) : action.modelData.title
            onClicked: page.host.sessionAction(action.modelData.id)
          }
        }
      }
    }

    Rectangle {
      width: parent.width
      height: Style.space(54)
      radius: Style.cornerRadius
      color: page.host.surface
      Label {
        anchors.left: parent.left
        anchors.leftMargin: Style.space(14)
        anchors.right: cancel.left
        anchors.verticalCenter: parent.verticalCenter
        text: page.confirmation
        color: page.host.armedAction ? page.host.ink : page.host.dimInk
        font.pixelSize: Style.font.bodySmall
        wrapMode: Text.WordWrap
      }
      RoundButton {
        id: cancel
        anchors.right: parent.right
        anchors.rightMargin: Style.space(12)
        anchors.verticalCenter: parent.verticalCenter
        visible: !!page.host.armedAction
        glyph: Glyphs.close
        tooltipText: page.host.t("edit.cancel")
        onClicked: page.host.armedAction = ""
      }
    }
  }
}
