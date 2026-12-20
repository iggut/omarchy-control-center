import QtQuick
import QtQuick.Controls
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Navigation row inside the sidebar rail. The active item gets a soft accent
// pill and accent glyph; hover lifts with a neutral tonal fill. With
// `expanded` the label sits beside the glyph, otherwise a tooltip names it.
Item {
  id: root

  property string glyph: ""
  property string label: ""
  property bool active: false
  property bool expanded: false
  property bool draggable: false
  property color foreground: Commons.Color.popups.text
  property color accent: Commons.Color.accent
  signal clicked()
  signal dragStarted()
  signal dragMoved(real deltaY)
  signal dragFinished()

  readonly property bool hot: mouse.containsMouse

  implicitWidth: Style.space(150)
  implicitHeight: Style.space(32)

  Rectangle {
    anchors.fill: parent
    radius: Math.max(6, Style.cornerRadius - 4)
    color: root.active ? Util.alpha(root.accent, 0.18)
      : root.hot ? Util.alpha(root.foreground, 0.07)
      : "transparent"
    border.width: root.active ? Math.max(1, Style.space(1)) : 0
    border.color: Util.alpha(root.accent, 0.28)

    Behavior on color { ColorAnimation { duration: Style.duration(120) } }

    Row {
      anchors.verticalCenter: parent.verticalCenter
      anchors.left: parent.left
      anchors.right: root.expanded ? parent.right : undefined
      anchors.leftMargin: root.expanded ? Style.space(9) : Math.round((parent.width - glyphText.implicitWidth) / 2)
      anchors.rightMargin: root.expanded ? Style.space(6) : 0
      spacing: Style.space(8)

      Text {
        id: glyphText
        anchors.verticalCenter: parent.verticalCenter
        textFormat: Text.PlainText
        text: root.glyph
        color: root.active ? root.accent : Util.alpha(root.foreground, root.hot ? 0.95 : 0.72)
        font.family: Style.font.family
        font.pixelSize: Style.font.iconLarge
      }

      Text {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.expanded
        width: Math.max(0, parent.width - glyphText.implicitWidth - parent.spacing)
        textFormat: Text.PlainText
        text: root.label
        color: root.active ? root.accent : root.foreground
        font.family: Style.font.family
        font.pixelSize: Style.font.body
        font.bold: root.active
        elide: Text.ElideRight
      }
    }
  }

  MouseArea {
    id: mouse
    anchors.fill: parent
    hoverEnabled: true
    cursorShape: dragging ? Qt.ClosedHandCursor : (root.draggable ? Qt.OpenHandCursor : Qt.PointingHandCursor)

    property real pressSceneY: 0
    property bool dragging: false
    property bool dragged: false

    function sceneY(x, y) {
      var point = root.mapToItem(null, x, y)
      return point ? point.y : 0
    }

    onPressed: function(ev) {
      pressSceneY = sceneY(ev.x, ev.y)
      dragging = false
      dragged = false
    }

    // Scene coordinates keep the delta steady while the row itself follows
    // the pointer.
    onPositionChanged: function(ev) {
      if (!root.draggable || !mouse.pressed) return
      var delta = sceneY(ev.x, ev.y) - pressSceneY
      if (!dragging && Math.abs(delta) >= Style.space(4)) {
        dragging = true
        dragged = true
        root.dragStarted()
      }
      if (dragging) root.dragMoved(delta)
    }

    onReleased: function(ev) {
      if (!dragging) return
      dragging = false
      root.dragFinished()
    }

    onClicked: if (!dragged) root.clicked()
  }

  ToolTip {
    visible: !root.expanded && root.label !== "" && mouse.containsMouse && !mouse.dragging
    text: root.label
    delay: 400
    padding: 0
    background: BorderSurface {
      color: Commons.Color.tooltip.background
      borderSpec: Border.surfaceSpec("tooltip", "border", Commons.Color.tooltip.border, Math.max(1, Style.normalBorderWidth))
      radius: 0
    }
    contentItem: Text {
      textFormat: Text.PlainText
      text: root.label
      color: Commons.Color.tooltip.text
      font.family: Style.font.family
      font.pixelSize: Style.font.bodySmall
      leftPadding: Style.spacing.controlPaddingX
      rightPadding: Style.spacing.controlPaddingX
      topPadding: Style.spacing.controlPaddingY
      bottomPadding: Style.spacing.controlPaddingY
    }
  }
}
