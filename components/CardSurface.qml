import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// A themed surface for one block of content: a soft tonal fill and hairline
// border from the theme's ink and accent, an optional hover/active lift, and
// a padded column child. Children go into the column, so a card stacks its
// rows by default.
BorderSurface {
  id: root

  property color foreground: Commons.Color.popups.text
  property bool active: false
  property bool interactive: false
  property int padding: Style.space(12)
  property int contentSpacing: Style.space(8)
  default property alias content: holder.data
  readonly property bool hot: interactive && hover.hovered
  readonly property color accentColor: Commons.Color.accent
  signal clicked()

  implicitWidth: holder.implicitWidth + padding * 2 + borderLeft + borderRight
  implicitHeight: holder.implicitHeight + padding * 2 + borderTop + borderBottom
  radius: Style.cornerRadius
  color: active ? Util.alpha(accentColor, 0.12)
    : hot ? Util.alpha(foreground, 0.09)
    : Util.alpha(foreground, 0.055)
  borderSpec: Border.flat(active ? Util.alpha(accentColor, 0.36)
    : hot ? Util.alpha(foreground, 0.14)
    : Util.alpha(foreground, 0.075), Math.max(1, Style.space(1)))

  Behavior on color { ColorAnimation { duration: Style.duration(130) } }

  Column {
    id: holder
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.top: parent.top
    anchors.margins: root.padding
    spacing: root.contentSpacing
  }

  MouseArea {
    anchors.fill: parent
    z: -1
    enabled: root.interactive
    cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
    onClicked: root.clicked()
  }

  HoverHandler { id: hover }
}
