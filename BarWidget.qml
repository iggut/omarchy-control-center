import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "Glyphs.js" as Glyphs

// Bar icon for the control center. Left click and right click both open it.
// A right click on empty bar space opens it too: the bar's own gesture area
// fills the strip and accepts only the left button, so this widget adds the
// right button and ignores clicks that land on a module.
BarWidget {
  id: root
  moduleName: "iggut.control-center"

  // The bar surface's empty-space MouseArea, once found. Null until the bar
  // has built this screen's strip. A few deferred passes cover a strip that
  // is still being built; nothing keeps running after that.
  property var emptyBarGesture: null
  property int emptyBarAttachTries: 0

  // Set by `omarchy agent look plugin --set preload=true` so the panel
  // tree is built for the preview's error log.
  property bool preload: false

  readonly property bool opened: panelLoader.item ? panelLoader.item.opened === true : false
  readonly property bool popoutSwitchClosing: panelLoader.item ? panelLoader.item.popoutSwitchClosing === true : false

  function useAnchor(item) {
    var target = panelLoader.item
    if (target && "anchorItem" in target) target.anchorItem = item || button
  }

  // The icon and IPC open under the icon. An empty-bar right click passes
  // the click mark so the card is placed on that spot instead.
  function open(anchor) {
    root.useAnchor(anchor || button)
    if (panelLoader.item) panelLoader.item.open()
  }

  function close() {
    if (panelLoader.item) panelLoader.item.close()
  }

  function togglePanel() {
    if (panelLoader.item) panelLoader.item.toggle()
  }

  function closeForPopoutSwitch() {
    if (panelLoader.item) panelLoader.item.closeForPopoutSwitch()
  }

  function injectPanel() {
    var target = panelLoader.item
    if (!target) return
    if ("bar" in target) target.bar = root.bar
    if ("settings" in target) target.settings = root.settings
    if ("anchorItem" in target && !target.anchorItem) target.anchorItem = button
    if ("hostWidget" in target) target.hostWidget = root
    if ("preload" in target) target.preload = root.preload
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  onBarChanged: {
    injectPanel()
    Qt.callLater(attachEmptyBarGesture)
  }
  onSettingsChanged: injectPanel()
  onPreloadChanged: injectPanel()
  Component.onCompleted: Qt.callLater(attachEmptyBarGesture)

  // CenterGestureArea is the only MouseArea in the shell with this hold
  // interval. It fills the strip under the widgets. There is no plugin hook
  // for that strip, so the interval is how this widget recognizes it.
  function gestureLive(area) {
    if (!area) return false
    try {
      return area.parent !== null && area.pressAndHoldInterval === 200
    } catch (e) {
      return false
    }
  }

  function itemWindow(item) {
    try {
      return item && item.Window ? item.Window.window : null
    } catch (e) {
      return null
    }
  }

  // One shell hosts a bar window per monitor. Walking to the top of the
  // item tree can enter every window, so a gesture only counts when it is
  // on this widget's window.
  function sameWindow(a, b) {
    var left = root.itemWindow(a)
    var right = root.itemWindow(b)
    if (!left || !right) return true
    return left === right
  }

  function topItem(item) {
    var node = item
    var guard = 0
    while (node && node.parent && guard < 40) {
      node = node.parent
      guard++
    }
    return node
  }

  function findGesture(node, depth) {
    if (!node || depth > 40) return null
    if (node.pressAndHoldInterval === 200 && root.sameWindow(node, root)) return node
    var kids = node.children
    if (!kids) return null
    for (var i = 0; i < kids.length; i++) {
      var found = findGesture(kids[i], depth + 1)
      if (found) return found
    }
    return null
  }

  function attachEmptyBarGesture() {
    if (root.gestureLive(root.emptyBarGesture) && root.sameWindow(root.emptyBarGesture, root)) return
    root.emptyBarGesture = null
    var area = root.findGesture(root.topItem(root), 0)
    if (area) {
      root.emptyBarGesture = area
      return
    }
    if (root.emptyBarAttachTries >= 8) return
    root.emptyBarAttachTries++
    Qt.callLater(root.attachEmptyBarGesture)
  }

  // Module slots are not on the plugin bar API. A slot is the only item in
  // the bar tree with a widgetKey, so the click can be tested against those.
  function collectSlots(node, depth, out) {
    if (!node || depth > 40 || out.length > 64) return
    if (typeof node.widgetKey === "string" && node.visible === true && node.width >= 1 && node.height >= 1)
      out.push(node)
    var kids = node.children
    if (!kids) return
    for (var i = 0; i < kids.length; i++)
      root.collectSlots(kids[i], depth + 1, out)
  }

  // True when the release landed on a bar module. Those clicks belong to the
  // module, including ones that do not use the right button themselves.
  function pointerOnWidget(mouse) {
    var area = root.emptyBarGesture
    if (!area || !mouse) return true
    var scene
    try {
      scene = area.mapToItem(null, mouse.x, mouse.y)
    } catch (e) {
      return true
    }
    var slots = []
    root.collectSlots(root.topItem(area), 0, slots)
    var matched = []
    for (var n = 0; n < slots.length; n++) {
      if (root.sameWindow(slots[n], area)) matched.push(slots[n])
    }
    if (matched.length === 0) return true
    for (var i = 0; i < matched.length; i++) {
      var slot = matched[i]
      var local
      try {
        local = slot.mapFromItem(null, scene.x, scene.y)
      } catch (e2) {
        continue
      }
      if (!local) continue
      if (local.x >= 0 && local.y >= 0 && local.x < slot.width && local.y < slot.height) return true
    }
    return false
  }

  // A 1px mark in the bar strip. The panel centers on whatever it is
  // anchored to, so this mark is moved to the right-click.
  function placeClickAnchor(mouse) {
    var area = root.emptyBarGesture
    if (!area || !mouse) return false
    if (clickAnchor.parent !== area) clickAnchor.parent = area
    if (root.vertical) {
      clickAnchor.x = 0
      clickAnchor.y = Math.max(0, Math.min(mouse.y, Math.max(0, area.height - 1)))
      clickAnchor.width = Math.max(1, area.width)
      clickAnchor.height = 1
    } else {
      clickAnchor.x = Math.max(0, Math.min(mouse.x, Math.max(0, area.width - 1)))
      clickAnchor.y = 0
      clickAnchor.width = 1
      clickAnchor.height = Math.max(1, area.height)
    }
    return true
  }

  function onEmptyBarClicked(mouse) {
    if (!mouse || mouse.button !== Qt.RightButton) return
    if (root.pointerOnWidget(mouse)) return
    if (!root.placeClickAnchor(mouse)) return
    if (root.opened) root.useAnchor(clickAnchor)
    else root.open(clickAnchor)
  }

  Connections {
    target: root.emptyBarGesture
    function onClicked(mouse) { root.onEmptyBarClicked(mouse) }
  }

  // Holds the right button on the gesture area only while this widget is on
  // the bar. Removing the widget restores the bar's own left-button binding.
  Binding {
    target: root.emptyBarGesture
    property: "acceptedButtons"
    value: Qt.LeftButton | Qt.RightButton
    when: root.emptyBarGesture !== null
  }

  Commons.Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  Loader {
    id: panelLoader
    active: true
    source: Qt.resolvedUrl("Panel.qml")
    visible: false
    onLoaded: {
      root.injectPanel()
      Qt.callLater(root.injectPanel)
    }
  }

  ShellIpc {
    target: "iggut.control-center"

    function open(): void { root.open() }
    function close(): void { root.close() }
    function show(): void { root.open() }
    function hide(): void { root.close() }
    function toggle(): void { root.togglePanel() }
  }

  // Lives in the bar strip only while a right-click is placing the panel.
  // Parent starts here so the item is owned by this widget.
  Item {
    id: clickAnchor
    width: 1
    height: 1
    visible: false
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: Glyphs.viewDashboard
    slotSize: Style.bar.statusSlot
    tooltipText: strings.t("tooltip")
    active: root.opened

    onPressed: function(mouseButton) {
      root.useAnchor(button)
      root.togglePanel()
    }
  }
}
