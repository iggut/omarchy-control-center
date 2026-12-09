import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// A page body that scrolls when its content is taller than the panel, with a
// thin proportional scrollbar and wheel/touchpad support. Children stack in
// the column at `spacing`.
Flickable {
  id: root

  property int spacing: Style.space(10)
  property int bottomPadding: Style.space(2)
  default property alias content: column.data

  clip: true
  contentWidth: width
  contentHeight: column.height + bottomPadding
  boundsBehavior: Flickable.StopAtBounds
  flickableDirection: Flickable.VerticalFlick
  interactive: contentHeight > height

  Column {
    id: column
    width: root.width
    spacing: root.spacing
  }

  WheelScroll {
    flickable: root
    stepHeight: Style.spacing.popupRowHeight
  }

  Rectangle {
    id: scrollbar
    readonly property bool needed: root.contentHeight > root.height + 1
    width: Style.space(3)
    radius: width / 2
    color: Util.alpha(Commons.Color.foreground, 0.22)
    visible: needed && root.moving
    height: needed ? Math.max(Style.space(24), root.height * root.height / Math.max(1, root.contentHeight)) : 0
    x: root.width - width - Style.space(1)
    y: root.contentY + (root.height - height) * (root.contentY / Math.max(1, root.contentHeight - root.height))
    opacity: root.moving ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: Style.duration(140) } }
  }
}
