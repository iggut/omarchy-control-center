import QtQuick
import qs.Commons
import qs.Commons as Commons

// A miniature landscape, painted only when the geometry or palette changes.
// Distances are fractions of the banner height to keep the planet circular.
Canvas {
  id: scene
  readonly property color sky: Commons.Color.accent
  readonly property color sunlight: Commons.Color.warning
  readonly property color ground: Commons.Color.popups.background
  readonly property real curve: Style.cornerRadius
  onSkyChanged: requestPaint()
  onSunlightChanged: requestPaint()
  onGroundChanged: requestPaint()
  onCurveChanged: requestPaint()
  onCanvasSizeChanged: requestPaint()
  onVisibleChanged: if (visible) requestPaint()

  onPaint: {
    if (width < 1 || height < 1) return
    var ctx = getContext("2d")
    ctx.reset()
    ctx.clearRect(0, 0, canvasSize.width, canvasSize.height)
    var w = 120 * width / height
    var scale = height / 120
    ctx.save()
    ctx.scale(scale, scale)
    var r = curve * 120 / height
    ctx.beginPath()
    ctx.roundedRect(0, 0, w, 120, r, r)
    ctx.clip()

    var seed = 17
    function random() {
      seed = (seed * 16807) % 2147483647
      return seed / 2147483647
    }
    function mix(a, b, f) {
      return Qt.rgba(a.r + f * (b.r - a.r), a.g + f * (b.g - a.g), a.b + f * (b.b - a.b), 1)
    }
    function disc(x, y, radius, brush) {
      ctx.beginPath()
      ctx.arc(x, y, radius, 0, Math.PI * 2)
      ctx.fillStyle = brush
      ctx.fill()
    }
    var night = mix(Qt.rgba(0.025, 0.04, 0.10, 1), ground, 0.12)
    var blue = mix(sky, Qt.rgba(0.42, 0.59, 1, 1), 0.26)
    var blush = mix(sunlight, Qt.rgba(1, 0.52, 0.63, 1), 0.64)
    var light = mix(blue, Qt.rgba(1, 1, 1, 1), 0.75)
    var horizon = ctx.createLinearGradient(0, 0, 0, 104)
    horizon.addColorStop(0, mix(night, blue, 0.16))
    horizon.addColorStop(0.52, mix(night, blue, 0.65))
    horizon.addColorStop(0.83, mix(blue, blush, 0.60))
    horizon.addColorStop(1, blush)
    ctx.fillStyle = horizon
    ctx.fillRect(0, 0, w, 120)
    var cx = w * 0.555
    var glow = ctx.createRadialGradient(cx, 81, 0, cx, 81, 130)
    glow.addColorStop(0, Util.alpha(blush, 0.85))
    glow.addColorStop(1, Util.alpha(blush, 0))
    ctx.fillStyle = glow
    ctx.fillRect(0, 0, w, 120)
    for (var i = 0; i < w * 0.44; i++) {
      var x = random() * w, y = random() * 81, size = random()
      ctx.globalAlpha = 0.24 + random() * 0.74
      disc(x, y, 0.25 + size * 0.55, light)
      if (size > 0.963) {
        ctx.fillRect(x - 2, y - 0.35, 4, 0.7)
        ctx.fillRect(x - 0.3, y - 2.8, 0.6, 5.6)
      }
    }
    ctx.globalAlpha = 1
    disc(cx + 85, 24, 5, light)
    disc(cx + 83.6, 23, 4.6, mix(night, blue, 0.38))

    ctx.save()
    ctx.translate(cx, 49)
    ctx.rotate(-0.245)
    function rings(front) {
      ctx.save()
      ctx.scale(1, 0.164)
      for (var j = 0; j < 17; j++) {
        ctx.beginPath()
        ctx.arc(0, 0, 50 + j * 1.45, front ? 0 : Math.PI, front ? Math.PI : Math.PI * 2)
        ctx.lineWidth = j === 13 ? 0.6 : 1.8
        ctx.strokeStyle = Util.alpha(j < 9 ? light : blush, j === 10 || j === 11 ? 0.04 : 0.34 + random() * 0.59)
        ctx.stroke()
      }
      ctx.restore()
    }
    rings(false)
    ctx.save()
    var face = ctx.createLinearGradient(0, -38, 0, 38)
    face.addColorStop(0, light)
    face.addColorStop(0.43, mix(blue, blush, 0.5))
    face.addColorStop(1, blue)
    disc(0, 0, 38, face)
    for (var band = -36; band < 37; band += 1.4) {
      ctx.beginPath()
      var reach = Math.sqrt(37 * 37 - band * band)
      ctx.moveTo(-reach, band)
      ctx.quadraticCurveTo(0, band + 8 * reach * reach / 1444, reach, band)
      ctx.strokeStyle = Util.alpha(random() > 0.45 ? blush : light, random() * 0.42)
      ctx.lineWidth = random() * 2.6
      ctx.stroke()
    }
    var shade = ctx.createRadialGradient(-28, -31, 5, -28, -31, 73)
    shade.addColorStop(0, Util.alpha(night, 0))
    shade.addColorStop(0.48, Util.alpha(night, 0.18))
    shade.addColorStop(0.72, Util.alpha(night, 0.83))
    shade.addColorStop(1, Util.alpha(night, 0.56))
    disc(0, 0, 38, shade)
    ctx.restore()
    rings(true)
    ctx.restore()

    // Overlapping ridgelines, with fine silhouettes on the nearer slopes.
    function ridge(base, amplitude, tint, trees) {
      var points = []
      var drift = 0
      ctx.beginPath()
      ctx.moveTo(0, 120)
      for (var px = 0; px <= w + 2; px += 2) {
        drift = drift * 0.91 + random() * 3 - 1.5
        var py = base - amplitude * Math.min(1, Math.abs(cx - px) / 148)
          + Math.sin(px * 0.048 + base) * 6 + Math.cos(px * 0.097) * 2 + drift
        ctx.lineTo(px, py)
        points.push(py)
      }
      ctx.lineTo(w + 2, 120)
      ctx.fillStyle = tint
      ctx.fill()
      if (!trees) return
      ctx.beginPath()
      for (var n = 0; n < points.length; n++) {
        var tx = n * 2, ty = points[n] + 2
        var h = 4 + Math.pow(random(), 3) * trees * Math.min(1, Math.abs(tx - cx) / 170)
        for (var layer = 0; layer < 3; layer++) {
          var span = h * (0.08 + layer * 0.03)
          ctx.moveTo(tx, ty - h + layer * h * 0.26)
          ctx.lineTo(tx - span, ty - h * 0.48 + layer * h * 0.26)
          ctx.lineTo(tx + span, ty - h * 0.48 + layer * h * 0.26)
        }
      }
      ctx.fill()
    }
    ridge(88, 34, mix(night, blue, 0.52), 0)
    ridge(95, 26, mix(night, blue, 0.33), 0)
    ridge(106, 26, mix(night, blue, 0.17), 11)
    ridge(121, 24, night, 36)
    var veil = ctx.createLinearGradient(0, 0, w, 0)
    veil.addColorStop(0, Util.alpha(night, 0.88))
    veil.addColorStop(0.23, Util.alpha(night, 0.59))
    veil.addColorStop(0.43, Util.alpha(night, 0))
    veil.addColorStop(0.69, Util.alpha(night, 0))
    veil.addColorStop(0.93, Util.alpha(night, 0.73))
    veil.addColorStop(1, Util.alpha(night, 0.82))
    ctx.fillStyle = veil
    ctx.fillRect(0, 0, w, 120)
    ctx.restore()
  }
}
