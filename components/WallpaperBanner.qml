import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

// A wide center crop keeps the clock and weather clear of the subject.
// The still and the prepared video use the same framing at every width.
Item {
  id: banner
  required property string posterUrl
  required property string videoUrl
  required property bool play
  signal playbackLoaded()
  readonly property color edge: "#10101b"
  readonly property bool unavailable: photo.status === Image.Error && !motion.active
  readonly property bool animate: play && visible && videoUrl !== "" && !Style.reduceMotion
  readonly property bool useNative: GraphicsInfo.api === GraphicsInfo.OpenGL && !nativeFailed
  property bool nativeFailed: false
  property string nativeUrl: ""

  // Check the build once per panel, only for an actual animation. The
  // one-time build may finish after closing, but it cannot start playback
  // unless the current banner still needs it.
  Process {
    id: build
    command: ["/usr/bin/nice", "-n", "10", "/usr/bin/env", "DESTDIR=", "PATH=/usr/bin", "/usr/bin/bash",
      decodeURIComponent(Qt.resolvedUrl("../tools/build-banner-player").toString().slice(7))]
    stdout: StdioCollector { id: result; waitForEnd: true }
    stderr: StdioCollector { waitForEnd: true }
    onExited: function(code) {
      var key = result.text.trim()
      var home = Quickshell.env("HOME") || ""
      if (code === 0 && /^[a-f0-9]{64}$/.test(key) && home.startsWith("/"))
        banner.nativeUrl = Util.fileUrl(home + "/.local/lib/omarchy-control-center/" + key + "/Player.qml")
      else
        banner.nativeFailed = true
    }
  }

  readonly property bool needsBuild: animate && useNative && !nativeUrl
  onNeedsBuildChanged: if (needsBuild && !build.running) build.running = true

  Rectangle {
    anchors.fill: parent
    radius: Style.cornerRadius
    color: banner.edge
  }

  Item {
    id: frame
    anchors.centerIn: parent
    anchors.horizontalCenterOffset: Math.min(parent.width * 0.04, Math.max(0, (parent.width - width) / 2 - Style.cornerRadius))
    width: Math.min(parent.width - Style.cornerRadius * 2, height * 2.85)
    height: parent.height
    clip: true

    Image {
      id: photo
      anchors.fill: parent
      source: banner.posterUrl
      sourceSize.width: Math.ceil(width * Screen.devicePixelRatio)
      sourceSize.height: Math.ceil(height * Screen.devicePixelRatio)
      asynchronous: true
      cache: false
      fillMode: Image.PreserveAspectCrop
    }

    // Each new source gets its own decoder. A late build never replays
    // a previous wallpaper or keeps a hidden panel rendering.
    Loader {
      id: motion
      anchors.fill: parent
      active: false
      asynchronous: true
      readonly property string player: banner.useNative ? banner.nativeUrl : Qt.resolvedUrl("WallpaperVideo.qml").toString()
      readonly property string clipUrl: banner.animate && player ? banner.videoUrl : ""
      function refresh() {
        active = false
        if (clipUrl) {
          setSource(player, { clipUrl: clipUrl })
          active = true
        }
      }
      onPlayerChanged: Qt.callLater(refresh)
      onClipUrlChanged: Qt.callLater(refresh)
      onLoaded: if (banner.animate) banner.playbackLoaded()
      onStatusChanged: if (status === Loader.Error && banner.useNative) banner.nativeFailed = true
      Connections {
        target: motion.item
        ignoreUnknownSignals: true
        function onPlayerFailed() { banner.nativeFailed = true }
      }
    }

    Rectangle {
      anchors.fill: parent
      gradient: Gradient {
        orientation: Gradient.Horizontal
        GradientStop { position: 0; color: banner.edge }
        GradientStop { position: 0.12; color: Util.alpha(banner.edge, 0.70) }
        GradientStop { position: 0.30; color: Util.alpha(banner.edge, 0) }
        GradientStop { position: 0.75; color: Util.alpha(banner.edge, 0) }
        GradientStop { position: 0.94; color: Util.alpha(banner.edge, 0.78) }
        GradientStop { position: 1; color: banner.edge }
      }
    }
  }
}
