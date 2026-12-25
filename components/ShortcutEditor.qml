import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../Glyphs.js" as Glyphs
import "../Tabs.js" as Tabs

Item {
  id: editor
  required property var host
  property var draft: []
  property int cursor: 0
  property bool followConfig: false
  readonly property var options: host.allShortcutIds
  onVisibleChanged: if (visible) {
    cursor = 0
    draft = host.shortcutIds.slice()
    followConfig = !host.savedShortcuts.length
    host.shortcutError = false
  }
  Keys.onPressed: function(event) {
    var key = Util.readingKey(event)
    if (key === Qt.Key_Escape) host.editingShortcuts = false
    else if (key === Qt.Key_Up || key === Qt.Key_Down) move(0, key === Qt.Key_Up ? -1 : 1)
    else if (key === Qt.Key_Left || key === Qt.Key_Right) move(key === Qt.Key_Left ? -1 : 1, 0)
    else if (key === Qt.Key_Space && !event.isAutoRepeat) pick(cursor, false)
    else if ((key === Qt.Key_Return || key === Qt.Key_Enter) && !event.isAutoRepeat) save()
    event.accepted = true
  }
  function move(dx, dy) {
    cursor = Math.max(0, Math.min(options.length - 1, cursor + (dy ? dy * grid.columns : dx)))
  }
  function pick(index, first) {
    if (host.savingShortcuts) return
    cursor = index
    var id = options[index]
    var list = draft.slice()
    var previous = list.indexOf(id)
    if (previous >= 0) list.splice(previous, 1)
    if (first && list.length < 12) list.unshift(id)
    else if (previous < 0 && list.length < 12) list.push(id)
    if (list.length === 0 || list.join() === draft.join()) return
    draft = list
    followConfig = false
  }
  function save() {
    if (!host.savingShortcuts) host.saveShortcuts(followConfig ? [] : draft)
  }

  PageHeader {
    id: heading
    width: parent.width
    glyph: Glyphs.tune
    title: editor.host.t("edit.title")
    detail: editor.host.t("edit.hint")
    trailing: Pill {
      foreground: editor.host.ink
      active: true
      text: editor.host.t("edit.counter").arg(Commons.I18n.formatNumber(editor.draft.length)).arg(Commons.I18n.formatNumber(12))
    }
  }
  Grid {
    id: grid
    anchors.top: heading.bottom
    anchors.bottom: hint.top
    anchors.topMargin: Style.space(14)
    anchors.bottomMargin: Style.space(12)
    width: parent.width
    columns: 4
    spacing: Style.space(8)
    Repeater {
      model: editor.options
      delegate: Rectangle {
        id: option
        required property int index
        required property string modelData
        readonly property int order: editor.draft.indexOf(modelData)
        readonly property bool picked: order >= 0
        width: (grid.width - grid.spacing * 3) / 4
        height: (grid.height - grid.spacing * 3) / 4
        radius: Style.cornerRadius
        color: picked ? editor.host.accentSoft : hit.containsMouse ? editor.host.surfaceRaised : editor.host.surface
        border.color: editor.cursor === index ? editor.host.accent : picked ? editor.host.accentLine : editor.host.hairline
        border.width: editor.cursor === index ? 2 : 1
        opacity: !picked && editor.draft.length >= 12 ? 0.45 : 1
        Column {
          anchors.centerIn: parent
          width: parent.width - Style.space(8)
          spacing: Style.space(4)
          Text {
            anchors.horizontalCenter: parent.horizontalCenter
            textFormat: Text.PlainText
            text: editor.host.shortcutGlyph(option.modelData)
            color: option.picked ? editor.host.accent : editor.host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.iconLarge
          }
          Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            textFormat: Text.PlainText
            text: editor.host.t("shortcut." + option.modelData)
            color: editor.host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.body
            elide: Text.ElideRight
          }
        }
        Text {
          anchors.top: parent.top
          anchors.right: parent.right
          anchors.margins: Style.space(7)
          visible: option.picked
          textFormat: Text.PlainText
          text: Commons.I18n.formatNumber(option.order + 1)
          font.family: Style.font.family
          font.pixelSize: Style.font.caption
          font.bold: true
          color: editor.host.accent
        }
        MouseArea {
          id: hit
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          acceptedButtons: Qt.LeftButton | Qt.RightButton
          Accessible.name: editor.host.t("shortcut." + option.modelData)
          Accessible.role: Accessible.CheckBox
          Accessible.checked: option.picked
          onClicked: event => editor.pick(option.index, event.button === Qt.RightButton)
        }
      }
    }
  }
  Text {
    id: hint
    anchors.bottom: controls.top
    anchors.bottomMargin: Style.space(12)
    textFormat: Text.PlainText
    text: editor.host.t(editor.host.shortcutError ? "edit.failed" : "edit.keys")
    color: editor.host.shortcutError ? editor.host.urgent : editor.host.dimInk
    font.family: Style.font.family
    font.pixelSize: Style.font.bodySmall
  }
  RowLayout {
    id: controls
    width: parent.width
    anchors.bottom: parent.bottom
    spacing: Style.space(8)
    enabled: !editor.host.savingShortcuts
    Button {
      iconText: Glyphs.refresh
      text: editor.host.t("edit.reset")
      onClicked: {
        editor.draft = editor.host.configuredShortcuts.slice()
        editor.followConfig = true
      }
    }
    Item { Layout.fillWidth: true }
    Button {
      text: editor.host.t("edit.cancel")
      onClicked: editor.host.editingShortcuts = false
    }
    Button {
      selected: true
      iconText: Glyphs.check
      text: editor.host.t("edit.save")
      onClicked: editor.save()
    }
  }
}
