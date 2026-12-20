import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../Glyphs.js" as Glyphs

// One selectable row: a tonal icon tile, title, optional subtitle, optional
// trailing value or glyph. Hover lifts it, `active` marks the current item
// with a soft accent pill, and `selected` is the keyboard cursor.
BorderSurface {
  id: root

  property color foreground: Commons.Color.popups.text
  property string glyph: ""
  property string title: ""
  property string subtitle: ""
  property string trailing: ""
  property string trailingGlyph: ""
  property bool active: false
  property bool selected: false
  property bool dimmed: false
  property bool showChevron: false
  signal clicked()
  signal rightClicked()

  readonly property bool hot: mouse.containsMouse
  readonly property color accentColor: Commons.Color.accent

  implicitHeight: Math.max(contentRow.implicitHeight + Style.space(10), Style.space(42))
  radius: Math.max(8, Style.cornerRadius - 2)
  color: active ? Util.alpha(accentColor, 0.13)
    : (hot || selected) ? Util.alpha(foreground, 0.065)
    : "transparent"
  borderSpec: active ? Border.flat(Util.alpha(accentColor, 0.30), Math.max(1, Style.space(1)))
    : selected ? Border.flat(Util.alpha(accentColor, 0.22), Math.max(1, Style.space(1)))
    : hot ? Border.flat(Util.alpha(foreground, 0.10), Math.max(1, Style.space(1)))
    : Border.none()
  opacity: dimmed ? 0.55 : 1

  Behavior on color { ColorAnimation { duration: Style.duration(110) } }

  Row {
    id: contentRow
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    anchors.leftMargin: Style.space(8)
    anchors.rightMargin: Style.space(8)
    spacing: Style.space(9)

    Rectangle {
      id: glyphBox
      visible: root.glyph !== ""
      width: visible ? Style.space(28) : 0
      height: width
      anchors.verticalCenter: parent.verticalCenter
      radius: Math.max(6, Style.cornerRadius - 6)
      color: root.active ? Util.alpha(root.accentColor, 0.20) : Util.alpha(root.foreground, 0.065)
      border.width: Math.max(1, Style.space(1))
      border.color: root.active ? Util.alpha(root.accentColor, 0.30) : Util.alpha(root.foreground, 0.05)

      Text {
        anchors.centerIn: parent
        textFormat: Text.PlainText
        text: root.glyph
        color: root.active ? root.accentColor : root.foreground
        font.family: Style.font.family
        font.pixelSize: Style.font.title
        horizontalAlignment: Text.AlignHCenter
      }
    }

    Column {
      width: Math.max(0, contentRow.width - (glyphBox.visible ? glyphBox.width + contentRow.spacing : 0)
        - (trailingRow.visible ? trailingRow.width + contentRow.spacing : 0))
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(1)

      Text {
        textFormat: Text.PlainText
        width: parent.width
        text: root.title
        color: root.foreground
        font.family: Style.font.family
        font.pixelSize: Style.font.body
        font.bold: root.active
        elide: Text.ElideRight
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        visible: root.subtitle !== ""
        text: root.subtitle
        color: Util.alpha(root.foreground, 0.58)
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        elide: Text.ElideRight
      }
    }

    Row {
      id: trailingRow
      visible: root.trailing !== "" || root.trailingGlyph !== "" || root.showChevron
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(5)

      Text {
        textFormat: Text.PlainText
        visible: root.trailing !== ""
        text: root.trailing
        color: Util.alpha(root.foreground, 0.66)
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        anchors.verticalCenter: parent.verticalCenter
      }

      Text {
        textFormat: Text.PlainText
        visible: root.trailingGlyph !== ""
        text: root.trailingGlyph
        color: root.accentColor
        font.family: Style.font.family
        font.pixelSize: Style.font.icon
        anchors.verticalCenter: parent.verticalCenter
      }

      Text {
        textFormat: Text.PlainText
        visible: root.showChevron
        text: Glyphs.chevronRight
        color: Util.alpha(root.foreground, 0.4)
        font.family: Style.font.family
        font.pixelSize: Style.font.bodySmall
        anchors.verticalCenter: parent.verticalCenter
      }
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    cursorShape: Qt.PointingHandCursor
    onClicked: function(button) {
      if (button.button === Qt.RightButton) root.rightClicked()
      else root.clicked()
    }
  }
}
