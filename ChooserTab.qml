import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "PixelFieldModel.js" as Model

// Tab 1: 10-Million-Color Randomized Chooser & 2D Continuous Spectrum Picker.
ColumnLayout {
  id: root

  required property var panelRoot
  required property var strings

  property string pickerChannel: "accent" // "accent" | "secondary" | "bg"
  property string bgModeFilter: "any"     // "any" | "oled" | "tinted" | "twilight" | "daylight"
  property string harmonyFilter: "random"
  property bool lockBg: false
  property bool lockAccent: false
  property bool lockSecondary: false
  property var rolledBatch: []

  function rollBatch() {
    rolledBatch = Model.generateRandomChooserBatch(12, panelRoot.draftColorCount, {
      harmony: harmonyFilter,
      bgMode: bgModeFilter,
      lockBgHex: lockBg ? panelRoot.draftBgHex : "",
      lockAccentHex: lockAccent ? panelRoot.draftAccentHex : "",
      lockSecondaryHex: lockSecondary ? panelRoot.draftSecondaryHex : ""
    })
  }

  Component.onCompleted: {
    if (rolledBatch.length === 0) rollBatch()
  }

  spacing: Style.space(8)

  RowLayout {
    Layout.fillWidth: true
    spacing: Style.space(6)

    Column {
      Layout.fillWidth: true
      spacing: 1
      Text {
        textFormat: Text.PlainText
        text: root.strings.t("studio.chooser.title")
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.body
        font.bold: true
      }
      Text {
        textFormat: Text.PlainText
        text: root.strings.t("studio.chooser.subtitle")
        color: Qt.darker(Commons.Color.popups.text, 1.35)
        font.family: Style.font.family
        font.pixelSize: Math.max(10, Style.font.caption - 1)
      }
    }

    Button {
      iconText: "\u{F049F}"
      text: root.strings.t("studio.action.rollBatch")
      selected: true
      bordered: true
      accent: root.panelRoot.draftAccentHex
      onClicked: root.rollBatch()
    }

    Button {
      iconText: "\u{F0193}"
      text: root.strings.t("studio.action.addToVariations")
      bordered: true
      onClicked: root.panelRoot.saveCurrentAsCustomVariation()
    }
  }

  // Channel selector + 2D Continuous Spectrum Picker
  RowLayout {
    Layout.fillWidth: true
    spacing: Style.space(6)

    Text {
      textFormat: Text.PlainText
      text: root.strings.t("studio.chooser.targetChannel")
      color: Qt.darker(Commons.Color.popups.text, 1.25)
      font.family: Style.font.family
      font.pixelSize: Style.font.caption
    }

    Repeater {
      model: [
        { key: "accent", label: "Accent" },
        { key: "secondary", label: "Secondary" },
        { key: "bg", label: "Base Bg" }
      ]
      delegate: Button {
        required property var modelData
        text: modelData.label
        selected: root.pickerChannel === modelData.key
        bordered: true
        fontSize: Style.font.caption
        horizontalPadding: Style.space(8)
        verticalPadding: Style.space(3)
        onClicked: {
          root.pickerChannel = modelData.key
          var hex = modelData.key === "bg"
            ? root.panelRoot.draftBgHex
            : (modelData.key === "secondary" ? root.panelRoot.draftSecondaryHex : root.panelRoot.draftAccentHex)
          spectrumPicker.syncCursorFromHex(hex)
        }
      }
    }

    Item { Layout.fillWidth: true }

    ToggleSwitch {
      checked: root.lockBg
      trackHeight: Style.space(14)
      onToggled: root.lockBg = !root.lockBg
    }
    Text {
      textFormat: Text.PlainText
      text: root.strings.t("studio.chooser.lockBg")
      color: Qt.darker(Commons.Color.popups.text, 1.2)
      font.family: Style.font.family
      font.pixelSize: Math.max(10, Style.font.caption - 1)
    }

    ToggleSwitch {
      checked: root.lockAccent
      trackHeight: Style.space(14)
      onToggled: root.lockAccent = !root.lockAccent
    }
    Text {
      textFormat: Text.PlainText
      text: root.strings.t("studio.chooser.lockAccent")
      color: Qt.darker(Commons.Color.popups.text, 1.2)
      font.family: Style.font.family
      font.pixelSize: Math.max(10, Style.font.caption - 1)
    }

    ToggleSwitch {
      checked: root.lockSecondary
      trackHeight: Style.space(14)
      onToggled: root.lockSecondary = !root.lockSecondary
    }
    Text {
      textFormat: Text.PlainText
      text: root.strings.t("studio.chooser.lockSecondary")
      color: Qt.darker(Commons.Color.popups.text, 1.2)
      font.family: Style.font.family
      font.pixelSize: Math.max(10, Style.font.caption - 1)
    }
  }

  SpectrumPicker {
    id: spectrumPicker
    Layout.fillWidth: true
    compact: true
    contrastBgHex: root.panelRoot.draftBgHex
    selectedHex: root.pickerChannel === "bg"
      ? root.panelRoot.draftBgHex
      : (root.pickerChannel === "secondary" ? root.panelRoot.draftSecondaryHex : root.panelRoot.draftAccentHex)
    onColorPicked: function(hex) {
      root.panelRoot.applyPickedChannelHex(root.pickerChannel, hex)
    }
  }

  // Backdrop + Harmony Filters for Randomized Chooser Batch
  Flow {
    Layout.fillWidth: true
    spacing: Style.space(4)

    Text {
      textFormat: Text.PlainText
      text: root.strings.t("studio.chooser.bgMode") + ":"
      color: Qt.darker(Commons.Color.popups.text, 1.3)
      font.family: Style.font.family
      font.pixelSize: Math.max(10, Style.font.caption - 1)
    }

    Repeater {
      model: ["any", "oled", "tinted", "twilight", "daylight"]
      delegate: Button {
        required property string modelData
        text: modelData
        selected: root.bgModeFilter === modelData
        bordered: true
        fontSize: Math.max(10, Style.font.caption - 1)
        horizontalPadding: Style.space(6)
        verticalPadding: Style.space(2)
        onClicked: {
          root.bgModeFilter = modelData
          root.rollBatch()
        }
      }
    }

    Text {
      textFormat: Text.PlainText
      text: " · " + root.strings.t("studio.creator.harmony") + ":"
      color: Qt.darker(Commons.Color.popups.text, 1.3)
      font.family: Style.font.family
      font.pixelSize: Math.max(10, Style.font.caption - 1)
    }

    Repeater {
      model: ["random", "spectrum", "prism", "triadic", "complementary", "analogous", "dualtone", "neon"]
      delegate: Button {
        required property string modelData
        text: modelData
        selected: root.harmonyFilter === modelData
        bordered: true
        fontSize: Math.max(10, Style.font.caption - 1)
        horizontalPadding: Style.space(6)
        verticalPadding: Style.space(2)
        onClicked: {
          root.harmonyFilter = modelData
          root.rollBatch()
        }
      }
    }
  }

  // Randomized Color Chooser Cards
  GridView {
    id: chooserGrid
    Layout.fillWidth: true
    Layout.fillHeight: true
    clip: true
    boundsBehavior: Flickable.StopAtBounds
    cellWidth: Math.max(140, Math.floor(width / 3))
    cellHeight: Style.space(64)
    model: root.rolledBatch

    delegate: Item {
      id: cell
      required property var modelData
      width: chooserGrid.cellWidth
      height: chooserGrid.cellHeight

      readonly property bool isChosen: root.panelRoot.selectedPresetId === cell.modelData.id

      BorderSurface {
        anchors.fill: parent
        anchors.margins: Style.space(3)
        radius: Style.cornerRadius
        color: cell.isChosen
          ? Style.selectedFillFor(Commons.Color.popups.text, cell.modelData.lit)
          : Qt.rgba(1, 1, 1, 0.04)
        borderSpec: Border.controlSpec(
          cell.isChosen ? "selected" : "normal",
          Commons.Color.popups.text,
          cell.modelData.lit
        )

        ColumnLayout {
          anchors.fill: parent
          anchors.margins: Style.space(6)
          spacing: Style.space(4)

          RowLayout {
            Layout.fillWidth: true
            spacing: 2
            Rectangle {
              width: Style.space(12)
              height: Style.space(10)
              radius: 2
              color: cell.modelData.bgHex
              border.width: 1
              border.color: Qt.rgba(1, 1, 1, 0.25)
            }
            Repeater {
              model: 5
              delegate: Rectangle {
                required property int index
                Layout.fillWidth: true
                height: Style.space(10)
                radius: 2
                color: {
                  var s = cell.modelData.stops
                  if (!s || s.length === 0) return cell.modelData.lit
                  var idx = Math.round((index / 4) * (s.length - 1))
                  return s[idx]
                }
              }
            }
          }

          RowLayout {
            Layout.fillWidth: true
            spacing: Style.space(4)
            Text {
              Layout.fillWidth: true
              textFormat: Text.PlainText
              text: cell.modelData.name
              color: Commons.Color.popups.text
              font.family: Style.font.family
              font.pixelSize: Style.font.caption
              font.bold: true
              elide: Text.ElideRight
            }
            Text {
              textFormat: Text.PlainText
              text: Number(cell.modelData.contrast || 0).toFixed(1) + ":1"
              color: (cell.modelData.contrast || 0) >= 4.5 ? "#9ece6a" : "#e0af68"
              font.family: Style.font.family
              font.pixelSize: Math.max(9, Style.font.caption - 2)
            }
          }

          Text {
            Layout.fillWidth: true
            textFormat: Text.PlainText
            text: cell.modelData.accentHex.toUpperCase() + " · " + cell.modelData.harmony
            color: Qt.darker(Commons.Color.popups.text, 1.4)
            font.family: Style.font.family
            font.pixelSize: Math.max(9, Style.font.caption - 2)
            elide: Text.ElideRight
          }
        }

        MouseArea {
          anchors.fill: parent
          cursorShape: Qt.PointingHandCursor
          onClicked: root.panelRoot.applyPreset(cell.modelData, cell.modelData.name, cell.modelData.id)
        }
      }
    }
  }
}
