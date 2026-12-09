import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// A themed surface for one block of content: panel fill and border tokens,
// an optional hover/active lift, and a padded column child. Children go into
// the column, so a card stacks its rows by default.
BorderSurface {
  id: root

  property color foreground: Commons.Color.popups.text
  property bool active: false
  property bool interactive: false
  property int padding: Style.spacing.lg
  property int contentSpacing: Style.spacing.sm
  default property alias content: holder.data
  readonly property bool hot: interactive && hover.hovered
  signal clicked()

  implicitWidth: holder.implicitWidth + padding * 2 + borderLeft + borderRight
  implicitHeight: holder.implicitHeight + padding * 2 + borderTop + borderBottom
  radius: Style.cornerRadius
  color: active ? Style.selectedFillFor(foreground, Commons.Color.accent)
    : hot ? Style.hoverFillFor(foreground, Commons.Color.accent)
    : Style.normalFillFor(foreground, Commons.Color.accent)
  borderSpec: Border.controlSpec(active ? "selected" : (hot ? "hover-cursor" : "normal"), foreground, Commons.Color.accent)

  Behavior on color { ColorAnimation { duration: Style.duration(120) } }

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
