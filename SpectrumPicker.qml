import QtQuick
import QtQuick.Layouts
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "PixelFieldModel.js" as Model

// Continuous 24-bit (10M+ perceptual color) OKLCH spectrum canvas picker.
// Renders Hue (0..360) x Chroma (1..0) at the selected perceptual lightness.
BorderSurface {
  id: root

  property string selectedHex: "#7aa2f7"
  property string contrastBgHex: "#000000"
  property real lightnessNorm: 0.65
  property real cursorU: 0.61
  property real cursorV: 0.85
  property bool compact: false

  signal colorPicked(string hex)

  color: Qt.rgba(1, 1, 1, 0.03)
  borderSpec: Border.controlSpec("normal", Commons.Color.popups.text, root.selectedHex)
  radius: Style.cornerRadius
  implicitHeight: col.implicitHeight + Style.space(12)

  readonly property var lch: Model.hexToOklch(selectedHex)
  readonly property string colorName: Model.perceptualColorName(selectedHex)
  readonly property real contrastRatio: Model.wcagContrastRatio(contrastBgHex, selectedHex)

  function syncCursorFromHex(hex) {
    var c = Model.hexToOklch(hex)
    cursorU = Model.clamp(c.h / 360, 0, 1)
    lightnessNorm = Model.clamp((c.L - 0.12) / 0.84, 0, 1)
    var maxC = Math.max(0.001, Model._maxSrgbChroma(c.L, c.h))
    cursorV = Model.clamp(c.C / maxC, 0, 1)
  }

  function pickAt(px, py) {
    if (spectrumCanvas.width <= 1 || spectrumCanvas.height <= 1) return
    var u = Model.clamp(px / spectrumCanvas.width, 0, 1)
    var v = Model.clamp(1 - (py / spectrumCanvas.height), 0, 1)
    cursorU = u
    cursorV = v
    var hex = Model.sampleSpectrumHex(u, v, lightnessNorm)
    colorPicked(hex)
  }

  onLightnessNormChanged: {
    if (spectrumCanvas.available) spectrumCanvas.requestPaint()
  }

  ColumnLayout {
    id: col
    anchors.fill: parent
    anchors.margins: Style.space(6)
    spacing: Style.space(6)

    Item {
      Layout.fillWidth: true
      Layout.preferredHeight: root.compact ? Style.space(86) : Style.space(114)

      Canvas {
        id: spectrumCanvas
        anchors.fill: parent
        renderTarget: Canvas.Image
        renderStrategy: Canvas.Immediate

        onWidthChanged: if (available && width > 4 && height > 4) requestPaint()
        onHeightChanged: if (available && width > 4 && height > 4) requestPaint()
        onAvailableChanged: if (available && width > 4 && height > 4) requestPaint()

        onPaint: {
          var w = Math.floor(width)
          var h = Math.floor(height)
          if (w < 2 || h < 2) return
          var ctx = getContext("2d")
          if (!ctx) return

          // Sample at 4px cells for instant smooth continuous spectrum rendering.
          var step = 4
          var cols = Math.max(2, Math.ceil(w / step))
          var rows = Math.max(2, Math.ceil(h / step))
          var L = 0.12 + Model.clamp(root.lightnessNorm, 0, 1) * 0.84

          for (var ry = 0; ry < rows; ry++) {
            var v = 1 - (ry / Math.max(1, rows - 1))
            var yPx = ry * step
            for (var cx = 0; cx < cols; cx++) {
              var u = cx / Math.max(1, cols - 1)
              var hue = u * 360
              var maxC = Model._maxSrgbChroma(L, hue)
              var rgb = Model.oklchToRgb(L, v * maxC, hue)
              ctx.fillStyle = "rgb(" + rgb[0] + "," + rgb[1] + "," + rgb[2] + ")"
              ctx.fillRect(cx * step, yPx, step, step)
            }
          }
        }
      }

      Rectangle {
        width: Style.space(12)
        height: width
        radius: width / 2
        x: Model.clamp(root.cursorU * parent.width - width / 2, 0, Math.max(0, parent.width - width))
        y: Model.clamp((1 - root.cursorV) * parent.height - height / 2, 0, Math.max(0, parent.height - height))
        color: root.selectedHex
        border.width: 2
        border.color: "#ffffff"
      }

      MouseArea {
        anchors.fill: parent
        cursorShape: Qt.CrossCursor
        onPressed: function(m) { root.pickAt(m.x, m.y) }
        onPositionChanged: function(m) { if (pressed) root.pickAt(m.x, m.y) }
      }
    }

    RowLayout {
      Layout.fillWidth: true
      spacing: Style.space(8)

      Text {
        textFormat: Text.PlainText
        text: "L"
        color: Qt.darker(Commons.Color.popups.text, 1.25)
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }

      PanelSlider {
        Layout.fillWidth: true
        minimum: 0
        maximum: 100
        step: 1
        integer: true
        value: Math.round(root.lightnessNorm * 100)
        fillColor: root.selectedHex
        knobColor: root.selectedHex
        onMoved: function(v) {
          root.lightnessNorm = Model.clamp(v / 100, 0, 1)
          root.colorPicked(Model.sampleSpectrumHex(root.cursorU, root.cursorV, root.lightnessNorm))
        }
      }

      Text {
        Layout.preferredWidth: Style.space(34)
        horizontalAlignment: Text.AlignRight
        textFormat: Text.PlainText
        text: Math.round(root.lightnessNorm * 100) + "%"
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
      }
    }

    RowLayout {
      Layout.fillWidth: true
      spacing: Style.space(6)

      Rectangle {
        width: Style.space(14)
        height: width
        radius: Style.space(4)
        color: root.selectedHex
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.35)
      }

      Text {
        Layout.fillWidth: true
        textFormat: Text.PlainText
        text: root.colorName + " · " + root.selectedHex.toUpperCase()
          + " · OKLCH(" + Math.round(root.lch.L * 100) + "% "
          + root.lch.C.toFixed(2) + " " + Math.round(root.lch.h) + "°)"
        color: Commons.Color.popups.text
        font.family: Style.font.family
        font.pixelSize: Math.max(10, Style.font.caption - 1)
        elide: Text.ElideRight
      }

      Text {
        textFormat: Text.PlainText
        text: "CR " + root.contrastRatio.toFixed(1) + ":1"
        color: root.contrastRatio >= 4.5 ? "#9ece6a" : (root.contrastRatio >= 3.0 ? "#e0af68" : Commons.Color.urgent)
        font.family: Style.font.family
        font.pixelSize: Math.max(10, Style.font.caption - 1)
        font.bold: true
      }
    }
  }
}
