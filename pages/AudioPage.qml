import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// Output and input levels, mute, and the devices each one can route to.
Item {
  id: page
  property var host: null

  implicitHeight: scroll.contentHeight

  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: Style.space(10)

    PageHeader {
      width: parent.width
      glyph: host.outputMuted ? Glyphs.volumeOff : Glyphs.volumeHigh
      title: host.t("tab.audio")
      detail: host.outputPercent < 0 ? "" : Commons.I18n.formatNumber(host.outputPercent) + "%"
    }

    Row {
      width: parent.width
      spacing: Style.space(10)
      readonly property real cardHeight: Math.max(outputCard.implicitHeight, inputCard.implicitHeight, page.height - Style.space(122))

      CardSurface {
        id: outputCard
        height: parent.cardHeight
        width: (parent.width - parent.spacing) / 2
        padding: Style.space(12)
        contentSpacing: Style.space(7)

        Item {
          width: parent.width
          height: Math.max(outLabel.implicitHeight, outValue.implicitHeight, outMute.height)

          Text {
            id: outLabel
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: host.t("audio.output")
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.body
            font.bold: true
          }

          Text {
            id: outValue
            anchors.right: outMute.left
            anchors.rightMargin: Style.space(6)
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: host.outputPercent < 0 ? "--" : Commons.I18n.formatNumber(host.outputPercent) + "%"
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            font.bold: true
          }

          RoundButton {
            id: outMute
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            size: Style.space(26)
            glyph: host.outputMuted ? Glyphs.volumeOff : Glyphs.volumeHigh
            tooltipText: host.t(host.outputMuted ? "audio.unmute" : "audio.mute")
            foreground: host.ink
            active: host.outputMuted
            onClicked: host.toggleMute()
          }
        }

        PanelSlider {
          bar: host.bar
          width: parent.width
          minimum: 0
          maximum: 1
          step: 0.05
          value: host.outputPercent < 0 ? 0 : host.outputPercent / 100
          opacity: host.outputMuted ? 0.5 : 1
          trackColor: Util.alpha(host.ink, 0.12)
          fillColor: host.accent
          knobColor: host.accent
          Accessible.name: host.t("audio.output")
          onMoved: function(v) { host.setOutputVolume(v) }
          onRightClicked: host.toggleMute()
        }

        SectionLabel {
          width: parent.width
          visible: host.sinkRows.length > 0
          topPadding: Style.space(4)
          foreground: host.ink
          text: host.t("audio.outputDevices")
        }

        Repeater {
          model: sinkPager.items

          delegate: ListRow {
            required property var modelData
            width: parent.width
            foreground: host.ink
            glyph: modelData.name.indexOf("bluez") === 0 ? Glyphs.bluetoothConnected : Glyphs.speaker
            title: modelData.label
            active: modelData.active
            trailingGlyph: modelData.active ? Glyphs.check : ""
            onClicked: host.setDefaultSink(modelData)
          }
        }
        PageStepper {
          id: sinkPager
          host: page.host
          rows: page.host.sinkRows
          capacity: 4
        }
      }

      CardSurface {
        id: inputCard
        height: parent.cardHeight
        width: (parent.width - parent.spacing) / 2
        padding: Style.space(12)
        contentSpacing: Style.space(7)

        Item {
          width: parent.width
          height: Math.max(inLabel.implicitHeight, inValue.implicitHeight, inMute.height)

          Text {
            id: inLabel
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: host.t("audio.input")
            color: host.ink
            font.family: Style.font.family
            font.pixelSize: Style.font.body
            font.bold: true
          }

          Text {
            id: inValue
            anchors.right: inMute.left
            anchors.rightMargin: Style.space(6)
            anchors.verticalCenter: parent.verticalCenter
            textFormat: Text.PlainText
            text: host.inputPercent < 0 ? "--" : Commons.I18n.formatNumber(host.inputPercent) + "%"
            color: host.dimInk
            font.family: Style.font.family
            font.pixelSize: Style.font.caption
            font.bold: true
          }

          RoundButton {
            id: inMute
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            size: Style.space(26)
            glyph: host.inputMuted ? Glyphs.microphoneOff : Glyphs.microphone
            tooltipText: host.t(host.inputMuted ? "audio.unmute" : "audio.mute")
            foreground: host.ink
            active: host.inputMuted
            onClicked: host.toggleInputMute()
          }
        }

        PanelSlider {
          bar: host.bar
          width: parent.width
          minimum: 0
          maximum: 1
          step: 0.05
          value: host.inputPercent < 0 ? 0 : host.inputPercent / 100
          opacity: host.inputMuted ? 0.5 : 1
          enabled: host.inputPercent >= 0
          trackColor: Util.alpha(host.ink, 0.12)
          fillColor: host.accent
          knobColor: host.accent
          Accessible.name: host.t("audio.input")
          onMoved: function(v) { host.setInputVolume(v) }
          onRightClicked: host.toggleInputMute()
        }

        SectionLabel {
          width: parent.width
          visible: host.sourceRows.length > 0
          topPadding: Style.space(4)
          foreground: host.ink
          text: host.t("audio.inputDevices")
        }

        Repeater {
          model: sourcePager.items

          delegate: ListRow {
            required property var modelData
            width: parent.width
            foreground: host.ink
            glyph: Glyphs.microphone
            title: modelData.label
            active: modelData.active
            trailingGlyph: modelData.active ? Glyphs.check : ""
            onClicked: host.setDefaultSource(modelData)
          }
        }
        PageStepper {
          id: sourcePager
          host: page.host
          rows: page.host.sourceRows
          capacity: 4
        }
      }
    }

    ActionRow {
      width: parent.width
      foreground: host.ink
      glyph: Glyphs.tune
      text: host.t("audio.open")
      onClicked: host.openBuiltin("omarchy.audio")
    }
  }
}
