import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../Glyphs.js" as Glyphs

// Omarchy theme, background, window look, workspace layout, bar and dock controls.
Item {
  id: page
  property var host: null

  readonly property var layoutOptions: [
    { id: "dwindle", glyph: Glyphs.layoutTiling, label: host ? host.t("appearance.layoutTiling") : "" },
    { id: "floating", glyph: Glyphs.layoutFloating, label: host ? host.t("appearance.layoutFloating") : "" },
    { id: "scrolling", glyph: Glyphs.layoutScrolling, label: host ? host.t("appearance.layoutScrolling") : "" }
  ]

  readonly property var transparencyOptions: [
    { id: "opaque", glyph: Glyphs.windowOpaque, label: host ? host.t("appearance.opaque") : "" },
    { id: "transparent", glyph: Glyphs.windowTransparent, label: host ? host.t("appearance.transparent") : "" },
    { id: "glassy", glyph: Glyphs.windowGlassy, label: host ? host.t("appearance.glassy") : "" }
  ]

  readonly property var cornerOptions: [
    { id: "theme", glyph: Glyphs.palette, label: host ? host.t("appearance.cornersTheme") : "" },
    { id: "sharp", glyph: Glyphs.cornersSharp, label: host ? host.t("appearance.cornersSharp") : "" },
    { id: "rounded", glyph: Glyphs.cornersRounded, label: host ? host.t("appearance.cornersRounded") : "" }
  ]

  readonly property var barBgOptions: [
    { id: "opaque", glyph: Glyphs.windowOpaque, label: host ? host.t("appearance.opaque") : "" },
    { id: "glassy", glyph: Glyphs.windowGlassy, label: host ? host.t("appearance.glassy") : "" },
    { id: "none", glyph: Glyphs.windowTransparent, label: host ? host.t("appearance.clear") : "" }
  ]

  readonly property var dockOptions: [
    { id: "always", glyph: Glyphs.dock, label: host ? host.t("appearance.dockAlways") : "" },
    { id: "first-app", glyph: Glyphs.window, label: host ? host.t("appearance.dockFirstApp") : "" },
    { id: "hidden", glyph: Glyphs.eye, label: host ? host.t("appearance.dockHidden") : "" },
    { id: "off", glyph: Glyphs.close, label: host ? host.t("appearance.dockOff") : "" }
  ]

  component Setting: Row {
    id: settingRow
    required property string title
    required property var choices
    required property string current
    signal picked(string option)
    width: parent.width
    spacing: Style.space(5)
    Text {
      id: settingTitle
      width: Style.space(page.narrow ? 96 : 138)
      anchors.verticalCenter: parent.verticalCenter
      textFormat: Text.PlainText
      text: settingRow.title
      color: page.host.dimInk
      font.family: Style.font.family
      font.pixelSize: page.narrow ? Style.font.bodySmall : Style.font.body
      wrapMode: Text.WordWrap
    }
    Repeater {
      model: settingRow.choices
      delegate: ChoiceButton {
        required property var modelData
        width: (settingRow.width - settingTitle.width) / settingRow.choices.length - settingRow.spacing
        height: Style.space(34)
        compact: true
        glyph: width > Style.space(118) ? modelData.glyph : ""
        text: modelData.label
        tooltipText: modelData.label
        active: settingRow.current === modelData.id
        onClicked: settingRow.picked(modelData.id)
      }
    }
  }

  readonly property bool narrow: width < Style.space(540)
  implicitHeight: scroll.contentHeight
  PageScroll {
    id: scroll
    anchors.fill: parent
    spacing: Style.space(10)
    PageHeader {
      width: parent.width
      glyph: Glyphs.palette
      title: host.t("tab.appearance")
      detail: host.themeName
    }
    Row {
      width: parent.width
      spacing: Style.space(10)
      RoundImage {
        width: parent.width - pickers.width - parent.spacing
        height: pickers.height
        source: visible ? page.host.wallpaperPoster : ""
        placeholderGlyph: Glyphs.image
      }
      Column {
        id: pickers
        width: Style.space(142)
        spacing: Style.space(6)
        ChoiceButton {
          width: parent.width
          height: Style.space(30)
          compact: true
          glyph: Glyphs.theme
          text: page.host.t("appearance.chooseTheme")
          onClicked: page.host.chooseTheme()
        }
        ChoiceButton {
          width: parent.width
          height: Style.space(30)
          compact: true
          glyph: Glyphs.image
          text: page.host.t("appearance.chooseBackground")
          onClicked: page.host.chooseBackground()
        }
        ChoiceButton {
          width: parent.width
          height: Style.space(30)
          compact: true
          glyph: Glyphs.refresh
          text: page.host.t("command.next")
          onClicked: page.host.nextBackground()
        }
      }
    }

    CardSurface {
      width: parent.width
      padding: Style.space(10)
      contentSpacing: Style.space(8)
      Setting {
        title: page.host.t("appearance.layout")
        choices: page.layoutOptions
        current: page.host.workspaceLayout
        onPicked: option => page.host.setWorkspaceLayout(option)
      }
      Setting {
        title: page.host.t("appearance.transparency")
        choices: page.transparencyOptions
        current: page.host.windowTransparency
        onPicked: option => page.host.setWindowTransparency(option)
      }
      Setting {
        title: page.host.t("appearance.corners")
        choices: page.cornerOptions
        current: page.host.windowCorners
        onPicked: option => page.host.setWindowCorners(option)
      }
      Setting {
        title: page.host.t("appearance.barBackground")
        choices: page.barBgOptions
        current: page.host.barBackground
        onPicked: option => page.host.setBarBackground(option)
      }
      Setting {
        title: page.host.t("appearance.dockVisibility")
        choices: page.dockOptions
        current: page.host.dockVisibility
        onPicked: option => page.host.setDockVisibility(option)
      }
    }
    Row {
      width: parent.width
      spacing: Style.space(10)
      ToggleRow {
        width: (parent.width - parent.spacing) / 2
        glyph: Glyphs.windowGaps
        label: page.host.t("appearance.gaps")
        description: page.narrow ? "" : page.host.t(page.host.windowGapsOn ? "appearance.gapsOn" : "appearance.gapsOff")
        checked: page.host.windowGapsOn
        onClicked: page.host.toggleWindowGaps()
      }
      ToggleRow {
        width: (parent.width - parent.spacing) / 2
        glyph: Glyphs.animations
        label: page.host.t("appearance.animations")
        description: page.narrow ? "" : page.host.t(page.host.animationsOn ? "appearance.animationsOn" : "appearance.animationsOff")
        checked: page.host.animationsOn
        onClicked: page.host.toggleAnimations()
      }
    }
  }
}
