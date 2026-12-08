import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "PixelFieldModel.js" as Model

BarWidget {
  id: root
  moduleName: "linuxfruitsaladai.omx-base-bg"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  readonly property var bgService: bar && bar.shell ? bar.shell.serviceFor("linuxfruitsaladai.omx-base-bg") : null
  readonly property color swatchColor: bgService && bgService.activePalette && bgService.activePalette.hexes
    ? bgService.activePalette.hexes[3]
    : Commons.Color.accent
  readonly property bool studioOpen: bar && bar.shell ? bar.shell.isPluginOpen("linuxfruitsaladai.omx-base-bg") : false

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "\u{F03D8}"
    active: root.studioOpen
    useActiveColor: true
    tooltipText: Model.safePlainText(strings.t("widget.tooltip"), 120)

    onPressed: function(mouseButton) {
      if (mouseButton === Qt.RightButton) {
        if (root.bgService && typeof root.bgService.cycleBundledPreset === "function") {
          root.bgService.cycleBundledPreset()
        }
      } else if (mouseButton === Qt.MiddleButton) {
        if (root.bgService && typeof root.bgService.toggleWordmarkMode === "function") {
          root.bgService.toggleWordmarkMode()
        }
      } else {
        if (root.bar && root.bar.shell) {
          root.bar.shell.toggle("linuxfruitsaladai.omx-base-bg", "")
        }
      }
    }
  }

  Rectangle {
    id: accentDot
    width: Math.max(5, Style.space(6))
    height: width
    radius: width / 2
    color: root.swatchColor
    border.width: 1
    border.color: Commons.Color.background
    anchors.right: button.right
    anchors.bottom: button.bottom
    anchors.rightMargin: Math.max(2, Style.space(4))
    anchors.bottomMargin: Math.max(2, Style.space(4))
  }
}
