import QtQuick
import qs.Commons

// A compact 0..100 history line with a soft fill under it. Values arrive as
// a plain array of percentages; the canvas redraws whenever it changes.
Canvas {
  id: root

  property var values: []
  property real maximum: 100
  property color lineColor: "#ffffff"
  property color fillColor: Qt.rgba(lineColor.r, lineColor.g, lineColor.b, 0.14)

  onValuesChanged: requestPaint()
  onMaximumChanged: requestPaint()
  onLineColorChanged: requestPaint()
  onWidthChanged: requestPaint()
  onHeightChanged: requestPaint()

  onPaint: {
    var ctx = getContext("2d")
    ctx.clearRect(0, 0, width, height)
    var list = values || []
    if (list.length < 2 || width <= 0 || height <= 0) return
    var step = width / (list.length - 1)
    var scale = Math.max(1, Number(maximum) || 100)
    var points = []
    for (var i = 0; i < list.length; i++) {
      var n = Math.max(0, Math.min(scale, Number(list[i]) || 0))
      points.push({ x: i * step, y: height - (n / scale) * height })
    }

    ctx.beginPath()
    ctx.moveTo(points[0].x, points[0].y)
    for (var p = 1; p < points.length; p++) ctx.lineTo(points[p].x, points[p].y)
    ctx.lineTo(width, height)
    ctx.lineTo(0, height)
    ctx.closePath()
    ctx.fillStyle = fillColor
    ctx.fill()

    ctx.beginPath()
    ctx.moveTo(points[0].x, points[0].y)
    for (var q = 1; q < points.length; q++) ctx.lineTo(points[q].x, points[q].y)
    ctx.strokeStyle = lineColor
    ctx.lineWidth = 2
    ctx.lineJoin = "round"
    ctx.lineCap = "round"
    ctx.stroke()
  }
}
