import QtQuick
import qs.Commons

// Charge ring for the power card. `value` is 0..1.
Canvas {
  id: root

  property real value: 0
  property color ringColor: "#ffffff"
  property color trackColor: Qt.rgba(ringColor.r, ringColor.g, ringColor.b, 0.15)
  property int ringWidth: Math.max(4, Style.space(7))

  onValueChanged: requestPaint()
  onRingColorChanged: requestPaint()
  onWidthChanged: requestPaint()
  onHeightChanged: requestPaint()

  onPaint: {
    var ctx = getContext("2d")
    ctx.clearRect(0, 0, width, height)
    var cx = width / 2
    var cy = height / 2
    var radius = Math.max(1, Math.min(cx, cy) - ringWidth / 2)
    ctx.lineWidth = ringWidth
    ctx.lineCap = "round"

    ctx.beginPath()
    ctx.arc(cx, cy, radius, 0, Math.PI * 2)
    ctx.strokeStyle = trackColor
    ctx.stroke()

    var share = Math.max(0, Math.min(1, Number(value) || 0))
    if (share <= 0) return
    ctx.beginPath()
    ctx.arc(cx, cy, radius, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * share)
    ctx.strokeStyle = ringColor
    ctx.stroke()
  }
}
