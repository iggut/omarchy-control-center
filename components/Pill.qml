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

  readonly property color accentColor: Commons.Color.accent

  implicitWidth: pillRow.implicitWidth + Style.space(16)
  implicitHeight: pillRow.implicitHeight + Style.space(8)
  radius: height / 2
  color: active ? Util.alpha(accentColor, 0.15) : Util.alpha(foreground, 0.055)
  borderSpec: Border.flat(active ? Util.alpha(accentColor, 0.32) : Util.alpha(foreground, 0.08), Math.max(1, Style.space(1)))

  Row {
    id: pillRow
    anchors.centerIn: parent
    spacing: Style.space(4)

    Text {
      textFormat: Text.PlainText
      visible: root.glyph !== ""
      text: root.glyph
      color: root.active ? root.accentColor : Util.alpha(root.foreground, 0.8)
      font.family: Style.font.family
      font.pixelSize: Style.font.bodySmall
    }

    Text {
      textFormat: Text.PlainText
      visible: root.text !== ""
      text: root.text
      color: root.active ? root.accentColor : root.foreground
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
    }
  }
}
