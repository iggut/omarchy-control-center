import QtQuick
import QtQuick.Effects
import qs.Commons
import qs.Commons as Commons

// Rounded image with a tonal placeholder. The layer stays enabled for the
// whole life of the item: toggling it with `status` creates or deletes a
// QQuickShaderEffectSource child while Qt walks the item tree for a
// devicePixelRatio change, which crashes the shell when the panel window maps.
Item {
  id: root

  property string source: ""
  property int rounding: Style.cornerRadius
  property string placeholderGlyph: ""
  property color foreground: Commons.Color.popups.text
  property color placeholderColor: Util.alpha(foreground, 0.06)
  readonly property bool ready: source !== "" && image.status === Image.Ready

  Rectangle {
    anchors.fill: parent
    radius: root.rounding
    color: root.placeholderColor

    Text {
      anchors.centerIn: parent
      visible: root.placeholderGlyph !== ""
      textFormat: Text.PlainText
      text: root.placeholderGlyph
      color: Util.alpha(root.foreground, 0.3)
      font.family: Style.font.family
      font.pixelSize: Math.max(16, Math.round(Math.min(root.width, root.height) * 0.38))
    }
  }

  Image {
    id: image
    anchors.fill: parent
    visible: root.source !== "" && status === Image.Ready
    source: root.source
    asynchronous: true
    cache: false
    fillMode: Image.PreserveAspectCrop
    sourceSize.width: Math.round(width * 2)
    sourceSize.height: Math.round(height * 2)
    layer.enabled: true
    layer.effect: MultiEffect {
      maskEnabled: true
      maskSource: matte
    }
  }

  Rectangle {
    id: matte
    anchors.fill: parent
    radius: root.rounding
    visible: false
    layer.enabled: true
  }
}
