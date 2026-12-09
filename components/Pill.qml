import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Small status capsule: a glyph, a short value, and an optional lit state.
BorderSurface {
  id: root

  property color foreground: Commons.Color.popups.text
  property string glyph: ""
  property string text: ""
  property bool active: false

  implicitWidth: pillRow.implicitWidth + Style.space(12)
  implicitHeight: pillRow.implicitHeight + Style.space(5)
  radius: Style.cornerRadius
  color: active ? Style.selectedFillFor(foreground, Commons.Color.accent)
    : Style.normalFillFor(foreground, Commons.Color.accent)
  borderSpec: Border.controlSpec(active ? "selected" : "normal", foreground, Commons.Color.accent)

  Row {
    id: pillRow
    anchors.centerIn: parent
    spacing: Style.space(4)

    Text {
      textFormat: Text.PlainText
      visible: root.glyph !== ""
      text: root.glyph
      color: root.active ? Commons.Color.accent : root.foreground
      font.family: Style.font.family
      font.pixelSize: Style.font.bodySmall
    }

    Text {
      textFormat: Text.PlainText
      visible: root.text !== ""
      text: root.text
      color: root.foreground
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
    }
  }
}
