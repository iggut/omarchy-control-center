import QtQuick
import QtMultimedia

// Portable fallback for local videos. Leave the poster underneath
// until the first decoded frame arrives. There is no audio output or UI clock.
VideoOutput {
  id: output
  required property url clipUrl
  fillMode: VideoOutput.PreserveAspectCrop
  visible: sourceRect.width > 0 && player.error === MediaPlayer.NoError
  MediaPlayer {
    id: player
    videoOutput: output
    loops: MediaPlayer.Infinite
    source: output.clipUrl
    autoPlay: true
  }
}
