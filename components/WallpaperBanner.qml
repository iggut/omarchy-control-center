import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons

// A wide center crop keeps the clock and weather clear of the subject.
// The still and the prepared video use the same framing at every width.
Item {
  id: banner
  required property string wallpaperPath
  required property bool play
  readonly property bool unavailable: photo.status === Image.Error
  readonly property color edge: "#10101b"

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
      source: banner.wallpaperPath
      sourceSize.width: Math.round(width * 2)
      sourceSize.height: Math.round(height * 2)
      asynchronous: true
      cache: false
      fillMode: Image.PreserveAspectCrop
    }

    // Destroy the entire playback branch on close, page change, wallpaper
    // swap or reduced motion. A stale lookup cannot replace the next image.
    Loader {
      id: motion
      anchors.fill: parent
      readonly property string target: banner.play && banner.visible && !banner.unavailable
        && !Style.reduceMotion ? banner.wallpaperPath : ""
      active: false
      onTargetChanged: {
        active = false
        if (target) active = true
      }
      sourceComponent: Item {
        id: lookup
        readonly property string cacheHome: Quickshell.env("XDG_CACHE_HOME") || (Quickshell.env("HOME") + "/.cache")
        property string preview: ""

        // Identify the target of Omarchy's background symlink without
        // loading the wallpaper bytes or passing its filename to a shell.
        Process {
          command: ["/usr/bin/stat", "-Lc", "%d-%i-%s-%Y", "--", motion.target]
          running: true
          stdout: StdioCollector {
            waitForEnd: true
            onStreamFinished: {
              var key = text.trim()
              if (/^\d{1,20}-\d{1,20}-\d{1,20}-\d{1,20}$/.test(key) && lookup.cacheHome.startsWith("/"))
                lookup.preview = lookup.cacheHome + "/omarchy/control-center/banners/" + key
            }
          }
        }

        FileView {
          path: lookup.preview ? lookup.preview + ".ready" : ""
          printErrors: false
          onLoaded: {
            if (text() !== "1\n") return
            var local = lookup.preview.split("/").map(encodeURIComponent).join("/")
            video.setSource(Qt.resolvedUrl("WallpaperVideo.qml"), { clipUrl: "file://" + local + ".mp4" })
          }
        }
        Loader {
          id: video
          anchors.fill: parent
          asynchronous: true
        }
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
