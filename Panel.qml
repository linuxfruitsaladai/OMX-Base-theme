import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "PixelFieldModel.js" as Model

Item {
  id: root

  property string omarchyPath: Quickshell.env("OMARCHY_PATH")
  property var shell: null
  property var manifest: null
  property var service: null

  property bool opened: false
  property int activeTab: 0 // 0 = Variations, 1 = 10M Chooser, 2 = Creator, 3 = Wallpapers, 4 = Plugins
  property string activeCategory: "all"
  property string searchQuery: ""
  property string editingTarget: "desktop" // "desktop" | "lockscreen" | "lukspage" | "all"
  readonly property string editingTargetLabel: {
    if (service && service.syncTogether) return strings.t("studio.plugins.targetAll")
    if (editingTarget === "lockscreen") return strings.t("studio.plugins.targetLockscreen")
    if (editingTarget === "lukspage") return strings.t("studio.plugins.targetLukspage")
    return strings.t("studio.plugins.targetDesktop")
  }

  // Draft palette state edited in the studio
  property string draftName: ""
  property string draftBgHex: "#000000"
  property string draftAccentHex: "#7aa2f7"
  property string draftSecondaryHex: "#0db9d7"
  property string draftHarmony: "classic"
  property int draftColorCount: 5
  property var draftCustomAnchors: null
  property bool draftShowWordmark: true
  property string draftWordmarkText: "OMARCHY"
  property string draftEtchMode: "laseretch"
  property bool autoApplyLive: false
  property string selectedPresetId: ""
  property string statusMessage: ""
  property bool statusError: false

  // HSL sliders state
  property real accentHue: 221
  property real accentSat: 89
  property real accentLight: 73
  property real bgLight: 0
  property real secondaryHue: 189
  property bool syncingFromSpec: false

  readonly property var draftPaletteSpec: Model.generatePaletteFromColors(
    draftBgHex,
    draftAccentHex,
    draftSecondaryHex,
    draftHarmony,
    draftColorCount,
    draftCustomAnchors
  )
  readonly property var draftPaletteObj: Model.buildPaletteObject(draftPaletteSpec, Commons.Color.urgent)
  readonly property real draftContrast: Model.wcagContrastRatio(draftBgHex, draftPaletteObj.hexes[3] || draftAccentHex)
  readonly property string draftPerceptualName: Model.perceptualColorName(draftAccentHex)

  // Sample up to 32 evenly spaced stops for the compact strip preview
  readonly property var previewSwatches: {
    var stops = draftPaletteObj.stops || []
    var maxSw = 32
    if (stops.length <= maxSw) return stops
    var out = []
    for (var i = 0; i < maxSw; i++) {
      var idx = Math.round((i / (maxSw - 1)) * (stops.length - 1))
      out.push(stops[idx])
    }
    return out
  }

  readonly property var allVariations: {
    var custom = (root.service && Array.isArray(root.service.customVariations)) ? root.service.customVariations : []
    return custom.concat(Model.ALL_COLOR_VARIATIONS)
  }

  readonly property var filteredVariations: {
    var all = root.allVariations
    var cat = root.activeCategory
    var q = String(root.searchQuery || "").trim().toLowerCase()
    var out = []
    for (var i = 0; i < all.length; i++) {
      var item = all[i]
      if (cat !== "all" && item.category !== cat) continue
      if (q) {
        var hay = (item.name + " " + item.accentHex + " " + item.bgHex + " " + item.category + " " + (item.harmony || "")).toLowerCase()
        if (hay.indexOf(q) === -1) continue
      }
      out.push(item)
    }
    return out
  }

  Commons.Translations {
    id: strings
    directory: Qt.resolvedUrl("i18n")
  }

  function open(payloadJson) {
    var payload = {}
    try { payload = JSON.parse(payloadJson || "{}") || {} } catch (e) {}
    if (payload.tab === "plugins" || payload.tab === "targets") activeTab = 4
    else if (payload.tab === "wallpapers") activeTab = 3
    else if (payload.tab === "creator") activeTab = 2
    else if (payload.tab === "chooser" || payload.tab === "randomizer") activeTab = 1
    else if (payload.tab === "colors" || payload.tab === "variations") activeTab = 0
    syncFromService()
    if (service && typeof service.refreshPluginStates === "function") service.refreshPluginStates()
    statusMessage = ""
    statusError = false
    opened = true
    Qt.callLater(function() {
      if (root.opened && keyCatcher) keyCatcher.forceActiveFocus()
    })
  }

  function close() {
    if (!opened) return
    opened = false
    if (root.shell) root.shell.hide("linuxfruitsaladai.omx-base-bg")
  }

  function toggle() {
    if (opened) close()
    else open("")
  }

  function syncFromService() {
    if (!service) return
    if (service.syncTogether) {
      editingTarget = "all"
    } else if (editingTarget === "all") {
      editingTarget = "desktop"
    }
    var targetEntry = service.specForTarget(editingTarget === "all" ? "desktop" : editingTarget)
    if (targetEntry && targetEntry.paletteSpec) {
      loadSpecIntoStudio(
        targetEntry.paletteSpec,
        targetEntry.showWordmark,
        targetEntry.presetId || "",
        "",
        targetEntry.wordmarkText || "OMARCHY",
        true
      )
      if (targetEntry.etchMode) draftEtchMode = targetEntry.etchMode
      return
    }
    var pal = service.activePalette
    if (pal && pal.spec) {
      loadSpecIntoStudio(pal.spec, !service.currentPixelFieldClean, service.activePresetId || "", "", service.activeWordmarkText || "OMARCHY", true)
    }
    if (service.preferredEtchMode) draftEtchMode = service.preferredEtchMode
  }

  function switchEditingTarget(targetKey) {
    if (service && service.syncTogether) service.setSyncTogether(false)
    editingTarget = targetKey
    if (!service) return
    var entry = service.specForTarget(targetKey)
    if (entry && entry.paletteSpec) {
      loadSpecIntoStudio(entry.paletteSpec, entry.showWordmark, entry.presetId || "", "", entry.wordmarkText || "OMARCHY", true)
      if (entry.etchMode) draftEtchMode = entry.etchMode
    }
  }

  function loadSpecIntoStudio(spec, showWm, presetId, labelName, wmText, adoptCount) {
    if (!spec) return
    syncingFromSpec = true
    draftBgHex = Model.normalizeHex(spec.bgHex || spec.bg || "#000000", "#000000")
    draftAccentHex = Model.normalizeHex(spec.accentHex || spec.lit || "#7aa2f7", "#7aa2f7")
    draftSecondaryHex = Model.normalizeHex(spec.secondaryHex || spec.mid || "#0db9d7", "#0db9d7")
    draftHarmony = Model.HARMONY_MODES.indexOf(spec.harmony) !== -1 ? spec.harmony : "classic"
    draftCustomAnchors = Array.isArray(spec.customAnchors) ? spec.customAnchors.slice(0, 6) : null
    if (adoptCount || (spec.harmony === "prism" && spec.colorCount > 5)) {
      draftColorCount = Model.clampColorCount(spec.colorCount || draftColorCount)
    }
    if (showWm !== undefined && showWm !== null) draftShowWordmark = !!showWm
    if (wmText !== undefined && wmText !== null) {
      draftWordmarkText = Model.safeWordmarkText(wmText)
      wordmarkTextField.text = draftWordmarkText
    }
    selectedPresetId = String(presetId || "")
    if (labelName !== undefined && labelName !== null) draftName = labelName

    var accHsl = Model.rgbToHsl(Model.parseHexRgb(draftAccentHex))
    accentHue = accHsl.h
    accentSat = Math.max(5, accHsl.s)
    accentLight = Math.max(8, Math.min(95, accHsl.l))

    var bgHsl = Model.rgbToHsl(Model.parseHexRgb(draftBgHex))
    bgLight = bgHsl.l

    var secHsl = Model.rgbToHsl(Model.parseHexRgb(draftSecondaryHex))
    secondaryHue = secHsl.h

    bgHexField.text = draftBgHex
    accentHexField.text = draftAccentHex
    secHexField.text = draftSecondaryHex
    syncingFromSpec = false
  }

  function updateAccentFromSliders() {
    if (syncingFromSpec) return
    draftCustomAnchors = null
    draftAccentHex = Model.hslToHex(accentHue, accentSat, accentLight)
    selectedPresetId = ""
    accentHexField.text = draftAccentHex
    if (autoApplyLive) applyLiveNow(true)
  }

  function updateBgFromSlider() {
    if (syncingFromSpec) return
    var bgRgb = Model.parseHexRgb(draftBgHex)
    var hsl = Model.rgbToHsl(bgRgb)
    var h = hsl.s > 0 ? hsl.h : accentHue
    var s = bgLight <= 2 ? 0 : Math.min(45, hsl.s > 0 ? hsl.s : 30)
    draftBgHex = Model.hslToHex(h, s, bgLight)
    selectedPresetId = ""
    bgHexField.text = draftBgHex
    if (autoApplyLive) applyLiveNow(true)
  }

  function updateSecondaryFromSlider() {
    if (syncingFromSpec) return
    draftCustomAnchors = null
    draftSecondaryHex = Model.hslToHex(secondaryHue, Math.max(60, accentSat), Math.max(42, Math.min(72, accentLight)))
    selectedPresetId = ""
    secHexField.text = draftSecondaryHex
    if (autoApplyLive) applyLiveNow(true)
  }

  function applyPickedChannelHex(channel, hex) {
    var norm = Model.normalizeHex(hex, draftAccentHex)
    loadSpecIntoStudio({
      bgHex: channel === "bg" ? norm : draftBgHex,
      accentHex: channel === "accent" ? norm : draftAccentHex,
      secondaryHex: channel === "secondary" ? norm : draftSecondaryHex,
      harmony: draftHarmony,
      colorCount: draftColorCount
    }, draftShowWordmark, "", draftName, null, false)
    if (autoApplyLive) applyLiveNow(true)
  }

  function saveCurrentAsCustomVariation() {
    if (!service || typeof service.addCustomVariation !== "function") return
    var nameToSave = suggestedVariantName()
    var entry = service.addCustomVariation(draftPaletteSpec, nameToSave)
    if (entry) {
      selectedPresetId = entry.id
      statusError = false
      statusMessage = strings.t("studio.chooser.savedCustom").arg(entry.name)
    }
  }

  function applyPreset(preset, labelName, presetId) {
    loadSpecIntoStudio(preset, draftShowWordmark, presetId, labelName || "", null, true)
    if (autoApplyLive) applyLiveNow(true)
  }

  function randomizeVariation() {
    var spec = Model.generateRandomSpectrumSpec(root.draftColorCount, { harmony: "random", bgMode: "any", randomColorCount: true })
    loadSpecIntoStudio(spec, draftShowWordmark, "", spec.oklchLabel || "", null, true)
    if (autoApplyLive) applyLiveNow(true)
  }

  function applyLiveNow(silent) {
    if (!service) return
    var scope = service.syncTogether ? "all" : root.editingTarget
    service.applyLivePalette(draftPaletteSpec, draftShowWordmark, selectedPresetId, draftEtchMode, draftWordmarkText, scope)
    if (!silent) {
      statusError = false
      statusMessage = scope === "all"
        ? strings.t("studio.status.applied")
        : strings.t("studio.status.appliedTarget").arg(root.editingTargetLabel)
    }
  }

  function followThemeNow() {
    if (!service) return
    var scope = service.syncTogether ? "all" : root.editingTarget
    service.clearLiveOverride(scope)
    syncFromService()
    statusError = false
    statusMessage = strings.t("studio.status.reset")
  }

  function suggestedVariantName() {
    var typed = Model.safePlainText(draftName, 40)
    if (typed) return typed
    if (selectedPresetId) {
      var preset = Model.presetById(selectedPresetId)
      if (preset) return preset.name + (draftColorCount > 5 ? " " + draftColorCount + "c" : "")
    }
    return "Custom " + draftAccentHex.replace("#", "").toUpperCase() + (draftColorCount > 5 ? " " + draftColorCount + "c" : "")
  }

  function saveWallpaper(setImmediately) {
    if (!service || service.busySavingWallpaper) return
    var nameToSave = suggestedVariantName()
    statusError = false
    statusMessage = strings.t("studio.status.saving")
    service.saveVariantWallpaper(nameToSave, draftPaletteSpec, draftShowWordmark, setImmediately, draftWordmarkText)
  }

  function chooseBundledWallpaper(item) {
    if (!service || !item) return
    var themeDirPath = service.configHome + "/themes/omx-base/backgrounds/" + item.file
    var pluginDirPath = service.bundledWallpaperPath(item.file)
    var targetPath = service.currentThemeName === "omx-base" ? themeDirPath : pluginDirPath
    service.chooseWallpaper(targetPath, false)
    statusError = false
    statusMessage = strings.t("studio.status.chosen").arg(item.name)
  }

  function chooseSavedWallpaper(entry) {
    if (!service || !entry) return
    service.chooseWallpaper(entry.path, false)
    statusError = false
    statusMessage = strings.t("studio.status.chosen").arg(entry.name)
  }

  Connections {
    target: root.service
    function onVariantSaved(entry, ok, errorMessage) {
      if (ok) {
        root.statusError = false
        root.statusMessage = (entry && entry.path === root.service.currentBackground
          ? strings.t("studio.status.savedAndSet")
          : strings.t("studio.status.saved")).arg(entry ? entry.name : "")
      } else {
        root.statusError = true
        root.statusMessage = Model.safePlainText(errorMessage || "Save failed", 80)
      }
    }
    function onVariantDeleted(variantId) {
      root.statusError = false
      root.statusMessage = strings.t("studio.status.deleted")
    }
  }

  OverlayWindow {
    id: window
    shown: root.opened
    shownLayer: WlrLayer.Overlay
    shownKeyboardFocus: WlrKeyboardFocus.Exclusive

    readonly property int cardWidth: Math.min(Math.max(Style.space(780), width - Style.gapsOut * 4), Style.space(1080))
    readonly property int cardHeight: Math.min(Math.max(Style.space(540), height - Style.gapsOut * 4), Style.space(760))

    Rectangle {
      anchors.fill: parent
      color: Commons.Color.menu.scrim
      opacity: window.contentRevealed ? 1 : 0
      Behavior on opacity {
        NumberAnimation { duration: Style.duration(180); easing.type: Easing.OutCubic }
      }

      MouseArea {
        anchors.fill: parent
        onClicked: root.close()
      }
    }

    PanelKeyCatcher {
      id: keyCatcher
      anchors.centerIn: parent
      width: window.cardWidth
      height: window.cardHeight
      blocked: variantNameField.activeFocus
        || wordmarkTextField.activeFocus
        || bgHexField.activeFocus
        || accentHexField.activeFocus
        || secHexField.activeFocus
        || searchField.activeFocus
      onCloseRequested: root.close()

      MouseArea {
        anchors.fill: parent
        onClicked: {}
      }

      BorderSurface {
        id: card
        anchors.fill: parent
        color: Commons.Color.popups.background
        borderSpec: Border.localOrSurfaceSpec("popups", "border", Commons.Color.popups.border, Commons.Color.popups.border, Math.max(1, Style.space(2)))
        radius: Style.cornerRadius
        padding: Style.space(14)

        scale: window.contentRevealed ? 1 : 0.97
        opacity: window.contentRevealed ? 1 : 0
        Behavior on scale {
          NumberAnimation { duration: Style.duration(180); easing.type: Easing.Bezier; easing.bezierCurve: Style.easeOut }
        }
        Behavior on opacity {
          NumberAnimation { duration: Style.duration(180); easing.type: Easing.OutCubic }
        }

        ColumnLayout {
          anchors.fill: parent
          anchors.margins: Style.space(12)
          spacing: Style.space(10)

          // ---- Two-Row Responsive Header (never overflows card width) ----
          ColumnLayout {
            Layout.fillWidth: true
            spacing: Style.space(6)

            RowLayout {
              Layout.fillWidth: true
              spacing: Style.space(8)

              Column {
                Layout.fillWidth: true
                spacing: Style.space(1)
                Text {
                  width: parent.width
                  textFormat: Text.PlainText
                  text: strings.t("studio.title")
                  color: Commons.Color.popups.text
                  font.family: Style.font.family
                  font.pixelSize: Style.font.subtitle
                  font.bold: true
                  elide: Text.ElideRight
                }
                Text {
                  width: parent.width
                  textFormat: Text.PlainText
                  text: strings.t("studio.subtitle")
                  color: Qt.darker(Commons.Color.popups.text, 1.45)
                  font.family: Style.font.family
                  font.pixelSize: Style.font.caption
                  elide: Text.ElideRight
                }
              }

              Button {
                iconText: "\u{F049F}"
                text: strings.t("studio.action.randomize")
                bordered: true
                fontSize: Style.font.caption
                onClicked: root.randomizeVariation()
              }

              Button {
                text: strings.t("studio.action.followTheme")
                bordered: true
                fontSize: Style.font.caption
                onClicked: root.followThemeNow()
              }

              Button {
                iconText: "\u{F0156}"
                tooltipText: strings.t("studio.action.close")
                bordered: true
                onClicked: root.close()
              }
            }

            RowLayout {
              Layout.fillWidth: true
              spacing: Style.space(5)

              Button {
                Layout.fillWidth: true
                text: strings.t("studio.tab.variations") + " (" + root.allVariations.length + ")"
                iconText: "\u{F03D8}"
                selected: root.activeTab === 0
                bordered: true
                fontSize: Style.font.caption
                onClicked: root.activeTab = 0
              }
              Button {
                Layout.fillWidth: true
                text: strings.t("studio.tab.chooser")
                iconText: "\u{F049F}"
                selected: root.activeTab === 1
                bordered: true
                fontSize: Style.font.caption
                onClicked: root.activeTab = 1
              }
              Button {
                Layout.fillWidth: true
                text: strings.t("studio.tab.creator")
                iconText: "\u{F03EB}"
                selected: root.activeTab === 2
                bordered: true
                fontSize: Style.font.caption
                onClicked: root.activeTab = 2
              }
              Button {
                Layout.fillWidth: true
                text: strings.t("studio.tab.wallpapers") + (root.service ? " (" + (Model.BUNDLED_WALLPAPERS.length + root.service.savedVariants.length) + ")" : "")
                iconText: "\u{F02E9}"
                selected: root.activeTab === 3
                bordered: true
                fontSize: Style.font.caption
                onClicked: root.activeTab = 3
              }
              Button {
                Layout.fillWidth: true
                text: strings.t("studio.tab.plugins")
                iconText: "\u{F0431}"
                selected: root.activeTab === 4
                bordered: true
                fontSize: Style.font.caption
                onClicked: root.activeTab = 4
              }
            }
          }

          PanelSeparator { Layout.fillWidth: true }

          // ---- Main Two-Column Body --------------------------------------
          Item {
            id: bodyRow
            Layout.fillWidth: true
            Layout.fillHeight: true

            // ---- Left Column: Live Preview + Wordmark Rename + 5-100 Set + Pinned Save ----
            ColumnLayout {
              id: leftColumn
              anchors { top: parent.top; bottom: parent.bottom; left: parent.left }
              width: Math.max(Style.space(320), Math.min(Style.space(420), Math.round(bodyRow.width * 0.39)))
              spacing: Style.space(6)

              // Live PixelField Preview Canvas
              BorderSurface {
                Layout.fillWidth: true
                Layout.preferredHeight: Math.max(
                  Style.space(110),
                  Math.min(Style.space(172), Math.round(leftColumn.height * 0.25), Math.round(width * 9 / 16))
                )
                color: root.draftPaletteObj.bgCss
                borderSpec: Border.controlSpec("normal", Commons.Color.popups.text, root.draftAccentHex)
                radius: Style.cornerRadius
                clip: true

                DesktopPixelField {
                  id: previewField
                  anchors.fill: parent
                  active: root.opened
                  showWordmark: root.draftShowWordmark
                  wordmarkText: root.draftWordmarkText
                  minCellSize: 2.0
                  overridePaletteSpec: root.draftPaletteSpec
                  overrideEtchMode: root.draftEtchMode
                }

                MouseArea {
                  anchors.fill: parent
                  onPressed: function(m) { previewField.pointerPressed(m.x, m.y) }
                  onReleased: function(m) { previewField.pointerReleased(m.x, m.y) }
                }

                Rectangle {
                  anchors.top: parent.top
                  anchors.left: parent.left
                  anchors.margins: Style.space(6)
                  radius: Style.cornerRadius
                  color: Qt.rgba(0, 0, 0, 0.65)
                  width: previewTag.implicitWidth + Style.space(10)
                  height: previewTag.implicitHeight + Style.space(4)
                  Text {
                    id: previewTag
                    anchors.centerIn: parent
                    textFormat: Text.PlainText
                    text: (root.draftShowWordmark ? Model.safeWordmarkText(root.draftWordmarkText) : strings.t("studio.cleanMode"))
                      + " · " + root.draftColorCount + " " + strings.t("studio.colorsUnit")
                    color: root.draftPaletteObj.hexes[5]
                    font.family: Style.font.family
                    font.pixelSize: Style.font.caption
                  }
                }
              }

              // Multi-Color Set Strip (shows 5..100 colors sampled)
              RowLayout {
                Layout.fillWidth: true
                spacing: 2

                Rectangle {
                  width: Style.space(18)
                  height: Style.space(16)
                  radius: 2
                  color: root.draftPaletteObj.bgCss
                  border.width: 1
                  border.color: Qt.rgba(1, 1, 1, 0.22)
                }

                Repeater {
                  model: root.previewSwatches
                  delegate: Rectangle {
                    required property string modelData
                    Layout.fillWidth: true
                    height: Style.space(16)
                    radius: 2
                    color: modelData
                  }
                }
              }

              // Wordmark Toggle + Rename Input
              RowLayout {
                Layout.fillWidth: true
                spacing: Style.space(6)

                ToggleSwitch {
                  checked: root.draftShowWordmark
                  trackHeight: Style.space(18)
                  onToggled: {
                    root.draftShowWordmark = !root.draftShowWordmark
                    if (root.autoApplyLive) root.applyLiveNow(true)
                  }
                }

                Text {
                  textFormat: Text.PlainText
                  text: strings.t("studio.wordmark")
                  color: Commons.Color.popups.text
                  font.family: Style.font.family
                  font.pixelSize: Style.font.caption
                }

                TextField {
                  id: wordmarkTextField
                  Layout.fillWidth: true
                  verticalPadding: Style.space(3)
                  enabled: root.draftShowWordmark
                  placeholderText: strings.t("studio.wordmarkPlaceholder")
                  text: root.draftWordmarkText
                  onTextEdited: {
                    root.draftWordmarkText = Model.safeWordmarkText(text || "OMARCHY")
                    if (root.autoApplyLive) root.applyLiveNow(true)
                  }
                  onEditingFinished: {
                    var norm = Model.safeWordmarkText(text || "OMARCHY")
                    root.draftWordmarkText = norm
                    text = norm
                  }
                  Keys.onEscapePressed: keyCatcher.forceActiveFocus()
                }

                Button {
                  visible: root.draftWordmarkText !== "OMARCHY"
                  text: "↺"
                  bordered: true
                  fontSize: Style.font.caption
                  horizontalPadding: Style.space(6)
                  verticalPadding: Style.space(3)
                  onClicked: {
                    root.draftWordmarkText = "OMARCHY"
                    wordmarkTextField.text = "OMARCHY"
                    if (root.autoApplyLive) root.applyLiveNow(true)
                  }
                }
              }

              // Color Set Size (5 to 100 colors) + Quick Chips
              ColumnLayout {
                Layout.fillWidth: true
                spacing: Style.space(3)

                RowLayout {
                  Layout.fillWidth: true
                  spacing: Style.space(6)
                  Text {
                    textFormat: Text.PlainText
                    text: strings.t("studio.colorSetSize") + ": " + root.draftColorCount + " " + strings.t("studio.colorsUnit")
                    color: Commons.Color.popups.text
                    font.family: Style.font.family
                    font.pixelSize: Style.font.caption
                    font.bold: true
                  }
                  Item { Layout.fillWidth: true }
                  Repeater {
                    model: [1, 2, 3, 4, 5]
                    delegate: Button {
                      required property int modelData
                      text: String(modelData)
                      selected: root.draftColorCount === modelData
                      bordered: true
                      fontSize: Math.max(10, Style.font.caption - 1)
                      horizontalPadding: Style.space(7)
                      verticalPadding: Style.space(2)
                      onClicked: {
                        root.draftColorCount = modelData
                        if (root.autoApplyLive) root.applyLiveNow(true)
                      }
                    }
                  }
                }

                PanelSlider {
                  Layout.fillWidth: true
                  minimum: Model.COLOR_COUNT_MIN
                  maximum: Model.COLOR_COUNT_MAX
                  step: 1
                  integer: true
                  value: root.draftColorCount
                  fillColor: root.draftAccentHex
                  knobColor: root.draftAccentHex
                  onMoved: function(v) {
                    root.draftColorCount = Model.clampColorCount(v)
                    if (root.autoApplyLive) root.applyLiveNow(true)
                  }
                }
              }

              // Etch animation + Auto-apply (split cleanly so Flow never stretches column)
              ColumnLayout {
                Layout.fillWidth: true
                spacing: Style.space(4)

                RowLayout {
                  Layout.fillWidth: true
                  spacing: Style.space(6)
                  Text {
                    textFormat: Text.PlainText
                    text: strings.t("studio.etchMode")
                    color: Qt.darker(Commons.Color.popups.text, 1.3)
                    font.family: Style.font.family
                    font.pixelSize: Style.font.caption
                  }
                  Item { Layout.fillWidth: true }
                  ToggleSwitch {
                    checked: root.autoApplyLive
                    trackHeight: Style.space(16)
                    onToggled: {
                      root.autoApplyLive = !root.autoApplyLive
                      if (root.autoApplyLive) root.applyLiveNow(true)
                    }
                  }
                  Text {
                    textFormat: Text.PlainText
                    text: strings.t("studio.creator.autoApply")
                    color: Qt.darker(Commons.Color.popups.text, 1.2)
                    font.family: Style.font.family
                    font.pixelSize: Math.max(10, Style.font.caption - 1)
                  }
                }

                Flow {
                  Layout.fillWidth: true
                  spacing: Style.space(4)
                  Repeater {
                    model: Model.ETCH_MODES
                    delegate: Button {
                      required property string modelData
                      text: modelData
                      selected: root.draftEtchMode === modelData
                      bordered: true
                      fontSize: Math.max(10, Style.font.caption - 1)
                      horizontalPadding: Style.space(7)
                      verticalPadding: Style.space(2)
                      onClicked: {
                        root.draftEtchMode = modelData
                        previewField.triggerEtch(modelData)
                        if (root.autoApplyLive) root.applyLiveNow(true)
                      }
                    }
                  }
                }
              }

              // Target Mode Selector (Independent vs All 3 Together)
              RowLayout {
                Layout.fillWidth: true
                spacing: Style.space(4)

                Repeater {
                  model: [
                    { key: "desktop", labelKey: "studio.plugins.targetDesktop" },
                    { key: "lockscreen", labelKey: "studio.plugins.targetLockscreen" },
                    { key: "lukspage", labelKey: "studio.plugins.targetLukspage" },
                    { key: "all", labelKey: "studio.plugins.targetAll" }
                  ]
                  delegate: Button {
                    required property var modelData
                    readonly property bool syncAll: !!(root.service && root.service.syncTogether)
                    Layout.fillWidth: true
                    text: strings.t(modelData.labelKey)
                    selected: modelData.key === "all" ? syncAll : (!syncAll && root.editingTarget === modelData.key)
                    bordered: true
                    accent: !root.service ? root.draftAccentHex
                      : (modelData.key === "desktop" ? root.service.desktopAccentHex
                      : (modelData.key === "lockscreen" ? root.service.lockscreenAccentHex
                      : (modelData.key === "lukspage" ? root.service.lukspageAccentHex : root.draftAccentHex)))
                    fontSize: Math.max(10, Style.font.caption - 1)
                    horizontalPadding: Style.space(4)
                    verticalPadding: Style.space(2)
                    onClicked: {
                      if (!root.service) return
                      if (modelData.key === "all") {
                        root.service.setSyncTogether(true)
                        root.editingTarget = "all"
                      } else {
                        root.switchEditingTarget(modelData.key)
                      }
                    }
                  }
                }
              }

              Item { Layout.fillHeight: true }

              // Always-Visible Save & Apply Wallpaper Box
              BorderSurface {
                Layout.fillWidth: true
                color: Qt.rgba(1, 1, 1, 0.04)
                borderSpec: Border.controlSpec("normal", Commons.Color.popups.text, root.draftAccentHex)
                radius: Style.cornerRadius
                implicitHeight: saveBoxCol.implicitHeight + Style.space(14)

                ColumnLayout {
                  id: saveBoxCol
                  anchors.fill: parent
                  anchors.margins: Style.space(7)
                  spacing: Style.space(5)

                  TextField {
                    id: variantNameField
                    Layout.fillWidth: true
                    verticalPadding: Style.space(4)
                    placeholderText: strings.t("studio.variantNamePlaceholder")
                    text: root.draftName
                    onTextEdited: root.draftName = text
                    Keys.onEscapePressed: keyCatcher.forceActiveFocus()
                  }

                  RowLayout {
                    Layout.fillWidth: true
                    spacing: Style.space(6)

                    Button {
                      Layout.fillWidth: true
                      text: strings.t("studio.action.applyTo").arg(root.editingTargetLabel)
                      bordered: true
                      onClicked: root.applyLiveNow(false)
                    }
                    Button {
                      Layout.fillWidth: true
                      text: strings.t("studio.action.saveWallpaper")
                      iconText: "\u{F0193}"
                      bordered: true
                      enabled: !(root.service && root.service.busySavingWallpaper)
                      onClicked: root.saveWallpaper(false)
                    }
                  }

                  Button {
                    Layout.fillWidth: true
                    text: strings.t("studio.action.saveAndUse")
                    iconText: "\u{F02E9}"
                    selected: true
                    bordered: true
                    accent: root.draftAccentHex
                    enabled: !(root.service && root.service.busySavingWallpaper)
                    onClicked: root.saveWallpaper(true)
                  }

                  Text {
                    Layout.fillWidth: true
                    visible: root.statusMessage !== ""
                    textFormat: Text.PlainText
                    text: root.statusMessage
                    color: root.statusError ? Commons.Color.urgent : root.draftAccentHex
                    font.family: Style.font.family
                    font.pixelSize: Style.font.caption
                    elide: Text.ElideRight
                  }
                }
              }
            }

            // ---- Right Column: Tab 0 (Variations), Tab 1 (10M Chooser), Tab 2 (Creator), Tab 3 (Wallpapers), Tab 4 (Plugins) ----
            Item {
              id: rightColumn
              anchors {
                top: parent.top
                bottom: parent.bottom
                left: leftColumn.right
                right: parent.right
                leftMargin: Style.space(14)
              }

              // TAB 0: 320+ Variations Browser
              ColumnLayout {
                anchors.fill: parent
                visible: root.activeTab === 0
                spacing: Style.space(8)

                RowLayout {
                  Layout.fillWidth: true
                  spacing: Style.space(6)

                  TextField {
                    id: searchField
                    Layout.fillWidth: true
                    verticalPadding: Style.space(4)
                    placeholderText: strings.t("studio.searchPlaceholder")
                    text: root.searchQuery
                    onTextEdited: root.searchQuery = text
                    Keys.onEscapePressed: keyCatcher.forceActiveFocus()
                  }

                  Button {
                    visible: root.searchQuery !== ""
                    text: "×"
                    bordered: true
                    onClicked: {
                      root.searchQuery = ""
                      searchField.text = ""
                    }
                  }
                }

                Flow {
                  Layout.fillWidth: true
                  spacing: Style.space(5)
                  Repeater {
                    model: Model.VARIATION_CATEGORIES
                    delegate: Button {
                      required property string modelData
                      text: strings.t("studio.cat." + modelData)
                      selected: root.activeCategory === modelData
                      bordered: true
                      fontSize: Style.font.caption
                      horizontalPadding: Style.space(8)
                      verticalPadding: Style.space(4)
                      onClicked: root.activeCategory = modelData
                    }
                  }
                }

                GridView {
                  id: variationsGrid
                  Layout.fillWidth: true
                  Layout.fillHeight: true
                  clip: true
                  boundsBehavior: Flickable.StopAtBounds
                  cellWidth: Math.max(120, Math.floor(width / 3))
                  cellHeight: Style.space(48)
                  model: root.filteredVariations

                  delegate: Item {
                    id: varCell
                    required property var modelData
                    width: variationsGrid.cellWidth
                    height: variationsGrid.cellHeight

                    readonly property bool isChosen: root.selectedPresetId === varCell.modelData.id

                    BorderSurface {
                      anchors.fill: parent
                      anchors.margins: Style.space(3)
                      radius: Style.cornerRadius
                      color: varCell.isChosen
                        ? Style.selectedFillFor(Commons.Color.popups.text, varCell.modelData.lit)
                        : Qt.rgba(1, 1, 1, 0.04)
                      borderSpec: Border.controlSpec(
                        varCell.isChosen ? "selected" : "normal",
                        Commons.Color.popups.text,
                        varCell.modelData.lit
                      )

                      RowLayout {
                        anchors.fill: parent
                        anchors.margins: Style.space(6)
                        spacing: Style.space(7)

                        Rectangle {
                          width: Style.space(32)
                          height: Style.space(22)
                          radius: Math.max(2, Style.cornerRadius / 2)
                          color: varCell.modelData.bg
                          border.width: 1
                          border.color: varCell.modelData.mid

                          Row {
                            anchors.centerIn: parent
                            spacing: 1
                            Repeater {
                              model: (varCell.modelData.stops && varCell.modelData.stops.length > 0)
                                ? varCell.modelData.stops
                                : [varCell.modelData.dim, varCell.modelData.lit, varCell.modelData.crest]
                              delegate: Rectangle {
                                required property string modelData
                                width: 4; height: 12; radius: 1; color: modelData
                              }
                            }
                          }
                        }

                        Column {
                          Layout.fillWidth: true
                          spacing: 1
                          Text {
                            width: parent.width
                            textFormat: Text.PlainText
                            text: varCell.modelData.name
                            color: Commons.Color.popups.text
                            font.family: Style.font.family
                            font.pixelSize: Style.font.caption
                            font.bold: varCell.isChosen
                            elide: Text.ElideRight
                          }
                          Text {
                            width: parent.width
                            textFormat: Text.PlainText
                            text: varCell.modelData.lit.toUpperCase() + " · " + (varCell.modelData.colorCount || 5) + "c · " + (varCell.modelData.harmony || "classic")
                            color: Qt.darker(Commons.Color.popups.text, 1.45)
                            font.family: Style.font.family
                            font.pixelSize: Math.max(9, Style.font.caption - 2)
                            elide: Text.ElideRight
                          }
                        }
                      }

                      MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.applyPreset(varCell.modelData, varCell.modelData.name, varCell.modelData.id)
                      }

                      Button {
                        visible: String(varCell.modelData.id || "").indexOf("custom-") === 0
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.margins: Style.space(5)
                        z: 2
                        text: "×"
                        fontSize: Math.max(9, Style.font.caption - 2)
                        horizontalPadding: Style.space(4)
                        verticalPadding: 0
                        onClicked: if (root.service) root.service.removeCustomVariation(varCell.modelData.id)
                      }
                    }
                  }
                }

                Text {
                  Layout.fillWidth: true
                  visible: root.filteredVariations.length === 0
                  textFormat: Text.PlainText
                  text: strings.t("studio.variations.empty")
                  color: Qt.darker(Commons.Color.popups.text, 1.4)
                  font.family: Style.font.family
                  font.pixelSize: Style.font.caption
                }
              }

              // TAB 1: 10M Randomized Color Chooser & Continuous Spectrum Picker
              ChooserTab {
                anchors.fill: parent
                visible: root.activeTab === 1
                panelRoot: root
                strings: strings
              }

              // TAB 2: Custom Color Creator
              Flickable {
                id: creatorFlick
                anchors.fill: parent
                visible: root.activeTab === 2
                clip: true
                contentWidth: width
                contentHeight: creatorColumn.implicitHeight + Style.space(8)
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                  id: creatorColumn
                  width: creatorFlick.width - Style.space(6)
                  spacing: Style.space(10)

                  RowLayout {
                    Layout.fillWidth: true
                    spacing: Style.space(8)
                    PanelSectionHeader { text: strings.t("studio.creator.title") }
                    Item { Layout.fillWidth: true }
                    Text {
                      textFormat: Text.PlainText
                      text: root.draftPerceptualName + " · CR " + root.draftContrast.toFixed(1) + ":1"
                      color: root.draftContrast >= 4.5 ? "#9ece6a" : (root.draftContrast >= 3.0 ? "#e0af68" : Commons.Color.urgent)
                      font.family: Style.font.family
                      font.pixelSize: Style.font.caption
                      font.bold: true
                    }
                  }

                  Flow {
                    Layout.fillWidth: true
                    spacing: Style.space(6)
                    Text {
                      textFormat: Text.PlainText
                      text: strings.t("studio.creator.harmony")
                      color: Qt.darker(Commons.Color.popups.text, 1.25)
                      font.family: Style.font.family
                      font.pixelSize: Style.font.caption
                    }
                    Repeater {
                      model: Model.HARMONY_MODES
                      delegate: Button {
                        required property string modelData
                        text: modelData
                        selected: root.draftHarmony === modelData
                        bordered: true
                        fontSize: Style.font.caption
                        horizontalPadding: Style.space(8)
                        verticalPadding: Style.space(4)
                        onClicked: {
                          root.draftHarmony = modelData
                          root.draftCustomAnchors = null
                          root.selectedPresetId = ""
                          if (root.autoApplyLive) root.applyLiveNow(true)
                        }
                      }
                    }
                  }

                  // Primary Accent Box
                  BorderSurface {
                    Layout.fillWidth: true
                    color: Qt.rgba(1, 1, 1, 0.03)
                    borderSpec: Border.controlSpec("normal", Commons.Color.popups.text, Commons.Color.accent)
                    radius: Style.cornerRadius
                    implicitHeight: accentBoxCol.implicitHeight + Style.space(16)

                    ColumnLayout {
                      id: accentBoxCol
                      anchors.fill: parent
                      anchors.margins: Style.space(8)
                      spacing: Style.space(6)

                      RowLayout {
                        Layout.fillWidth: true
                        spacing: Style.space(8)
                        Rectangle {
                          width: Style.space(14); height: width; radius: width / 2
                          color: root.draftAccentHex
                          border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.3)
                        }
                        Text {
                          textFormat: Text.PlainText
                          text: strings.t("studio.creator.accent")
                          color: Commons.Color.popups.text
                          font.family: Style.font.family
                          font.pixelSize: Style.font.body
                          font.bold: true
                        }
                        Item { Layout.fillWidth: true }
                        TextField {
                          id: accentHexField
                          Layout.preferredWidth: Style.space(96)
                          verticalPadding: Style.space(4)
                          text: root.draftAccentHex
                          onEditingFinished: {
                            if (Model.isValidHex(text)) {
                              var norm = Model.normalizeHex(text, root.draftAccentHex)
                              root.loadSpecIntoStudio({
                                bgHex: root.draftBgHex,
                                accentHex: norm,
                                secondaryHex: root.draftSecondaryHex,
                                harmony: root.draftHarmony,
                                colorCount: root.draftColorCount
                              }, root.draftShowWordmark, "", root.draftName, null, false)
                              if (root.autoApplyLive) root.applyLiveNow(true)
                            } else {
                              text = root.draftAccentHex
                            }
                          }
                          Keys.onEscapePressed: keyCatcher.forceActiveFocus()
                        }
                      }

                      Flow {
                        Layout.fillWidth: true
                        spacing: Style.space(6)
                        Repeater {
                          model: Model.ACCENT_SWATCHES
                          delegate: Rectangle {
                            required property string modelData
                            width: Style.space(20); height: width; radius: Style.space(5)
                            color: modelData
                            border.width: root.draftAccentHex.toLowerCase() === modelData.toLowerCase() ? 2 : 1
                            border.color: root.draftAccentHex.toLowerCase() === modelData.toLowerCase() ? "#ffffff" : Qt.rgba(1, 1, 1, 0.2)
                            MouseArea {
                              anchors.fill: parent
                              cursorShape: Qt.PointingHandCursor
                              onClicked: {
                                root.loadSpecIntoStudio({
                                  bgHex: root.draftBgHex,
                                  accentHex: modelData,
                                  secondaryHex: root.draftSecondaryHex,
                                  harmony: root.draftHarmony,
                                  colorCount: root.draftColorCount
                                }, root.draftShowWordmark, "", root.draftName, null, false)
                                if (root.autoApplyLive) root.applyLiveNow(true)
                              }
                            }
                          }
                        }
                      }

                      RowLayout {
                        Layout.fillWidth: true
                        spacing: Style.space(8)
                        Text {
                          Layout.preferredWidth: Style.space(44)
                          textFormat: Text.PlainText
                          text: strings.t("studio.creator.hue")
                          color: Qt.darker(Commons.Color.popups.text, 1.25)
                          font.family: Style.font.family
                          font.pixelSize: Style.font.caption
                        }
                        PanelSlider {
                          Layout.fillWidth: true
                          minimum: 0; maximum: 359; step: 1; integer: true
                          value: root.accentHue
                          fillColor: root.draftAccentHex
                          knobColor: root.draftAccentHex
                          onMoved: function(v) { root.accentHue = v; root.updateAccentFromSliders() }
                        }
                        Text {
                          Layout.preferredWidth: Style.space(34)
                          horizontalAlignment: Text.AlignRight
                          textFormat: Text.PlainText
                          text: Math.round(root.accentHue) + "°"
                          color: Commons.Color.popups.text
                          font.family: Style.font.family
                          font.pixelSize: Style.font.caption
                        }
                      }

                      RowLayout {
                        Layout.fillWidth: true
                        spacing: Style.space(8)
                        Text {
                          Layout.preferredWidth: Style.space(44)
                          textFormat: Text.PlainText
                          text: strings.t("studio.creator.saturation")
                          color: Qt.darker(Commons.Color.popups.text, 1.25)
                          font.family: Style.font.family
                          font.pixelSize: Style.font.caption
                        }
                        PanelSlider {
                          Layout.fillWidth: true
                          minimum: 0; maximum: 100; step: 1; integer: true
                          value: root.accentSat
                          fillColor: root.draftAccentHex
                          onMoved: function(v) { root.accentSat = v; root.updateAccentFromSliders() }
                        }
                        Text {
                          Layout.preferredWidth: Style.space(34)
                          horizontalAlignment: Text.AlignRight
                          textFormat: Text.PlainText
                          text: Math.round(root.accentSat) + "%"
                          color: Commons.Color.popups.text
                          font.family: Style.font.family
                          font.pixelSize: Style.font.caption
                        }
                      }

                      RowLayout {
                        Layout.fillWidth: true
                        spacing: Style.space(8)
                        Text {
                          Layout.preferredWidth: Style.space(44)
                          textFormat: Text.PlainText
                          text: strings.t("studio.creator.lightness")
                          color: Qt.darker(Commons.Color.popups.text, 1.25)
                          font.family: Style.font.family
                          font.pixelSize: Style.font.caption
                        }
                        PanelSlider {
                          Layout.fillWidth: true
                          minimum: 8; maximum: 95; step: 1; integer: true
                          value: root.accentLight
                          fillColor: root.draftAccentHex
                          onMoved: function(v) { root.accentLight = v; root.updateAccentFromSliders() }
                        }
                        Text {
                          Layout.preferredWidth: Style.space(34)
                          horizontalAlignment: Text.AlignRight
                          textFormat: Text.PlainText
                          text: Math.round(root.accentLight) + "%"
                          color: Commons.Color.popups.text
                          font.family: Style.font.family
                          font.pixelSize: Style.font.caption
                        }
                      }
                    }
                  }

                  // Base Background & Secondary Tint Box
                  BorderSurface {
                    Layout.fillWidth: true
                    color: Qt.rgba(1, 1, 1, 0.03)
                    borderSpec: Border.controlSpec("normal", Commons.Color.popups.text, Commons.Color.accent)
                    radius: Style.cornerRadius
                    implicitHeight: baseBoxCol.implicitHeight + Style.space(16)

                    ColumnLayout {
                      id: baseBoxCol
                      anchors.fill: parent
                      anchors.margins: Style.space(8)
                      spacing: Style.space(6)

                      RowLayout {
                        Layout.fillWidth: true
                        spacing: Style.space(8)
                        Text {
                          textFormat: Text.PlainText
                          text: strings.t("studio.creator.baseBg")
                          color: Commons.Color.popups.text
                          font.family: Style.font.family
                          font.pixelSize: Style.font.body
                          font.bold: true
                        }
                        Flow {
                          Layout.fillWidth: true
                          spacing: Style.space(5)
                          Repeater {
                            model: Model.BASE_SWATCHES
                            delegate: Rectangle {
                              required property string modelData
                              width: Style.space(18); height: width; radius: Style.space(4)
                              color: modelData
                              border.width: root.draftBgHex.toLowerCase() === modelData.toLowerCase() ? 2 : 1
                              border.color: root.draftBgHex.toLowerCase() === modelData.toLowerCase() ? root.draftAccentHex : Qt.rgba(1, 1, 1, 0.22)
                              MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                  root.loadSpecIntoStudio({
                                    bgHex: modelData,
                                    accentHex: root.draftAccentHex,
                                    secondaryHex: root.draftSecondaryHex,
                                    harmony: root.draftHarmony,
                                    colorCount: root.draftColorCount
                                  }, root.draftShowWordmark, "", root.draftName, null, false)
                                  if (root.autoApplyLive) root.applyLiveNow(true)
                                }
                              }
                            }
                          }
                        }
                        TextField {
                          id: bgHexField
                          Layout.preferredWidth: Style.space(96)
                          verticalPadding: Style.space(4)
                          text: root.draftBgHex
                          onEditingFinished: {
                            if (Model.isValidHex(text)) {
                              var norm = Model.normalizeHex(text, root.draftBgHex)
                              root.loadSpecIntoStudio({
                                bgHex: norm,
                                accentHex: root.draftAccentHex,
                                secondaryHex: root.draftSecondaryHex,
                                harmony: root.draftHarmony,
                                colorCount: root.draftColorCount
                              }, root.draftShowWordmark, "", root.draftName, null, false)
                              if (root.autoApplyLive) root.applyLiveNow(true)
                            } else {
                              text = root.draftBgHex
                            }
                          }
                          Keys.onEscapePressed: keyCatcher.forceActiveFocus()
                        }
                      }

                      RowLayout {
                        Layout.fillWidth: true
                        spacing: Style.space(8)
                        Text {
                          Layout.preferredWidth: Style.space(56)
                          textFormat: Text.PlainText
                          text: strings.t("studio.creator.bgLightness")
                          color: Qt.darker(Commons.Color.popups.text, 1.25)
                          font.family: Style.font.family
                          font.pixelSize: Style.font.caption
                        }
                        PanelSlider {
                          Layout.fillWidth: true
                          minimum: 0; maximum: 96; step: 1; integer: true
                          value: root.bgLight
                          onMoved: function(v) { root.bgLight = v; root.updateBgFromSlider() }
                        }
                        Text {
                          Layout.preferredWidth: Style.space(34)
                          horizontalAlignment: Text.AlignRight
                          textFormat: Text.PlainText
                          text: Math.round(root.bgLight) + "%"
                          color: Commons.Color.popups.text
                          font.family: Style.font.family
                          font.pixelSize: Style.font.caption
                        }
                      }

                      RowLayout {
                        Layout.fillWidth: true
                        spacing: Style.space(8)
                        Rectangle {
                          width: Style.space(12); height: width; radius: width / 2
                          color: root.draftSecondaryHex
                          border.width: 1; border.color: Qt.rgba(1, 1, 1, 0.25)
                        }
                        Text {
                          Layout.preferredWidth: Style.space(76)
                          textFormat: Text.PlainText
                          text: strings.t("studio.creator.secondary")
                          color: Qt.darker(Commons.Color.popups.text, 1.25)
                          font.family: Style.font.family
                          font.pixelSize: Style.font.caption
                        }
                        PanelSlider {
                          Layout.fillWidth: true
                          minimum: 0; maximum: 359; step: 1; integer: true
                          value: root.secondaryHue
                          fillColor: root.draftSecondaryHex
                          knobColor: root.draftSecondaryHex
                          onMoved: function(v) {
                            root.secondaryHue = v
                            if (root.draftHarmony !== "dualtone" && root.draftHarmony !== "prism") root.draftHarmony = "dualtone"
                            root.updateSecondaryFromSlider()
                          }
                        }
                        TextField {
                          id: secHexField
                          Layout.preferredWidth: Style.space(86)
                          verticalPadding: Style.space(3)
                          text: root.draftSecondaryHex
                          onEditingFinished: {
                            if (Model.isValidHex(text)) {
                              var norm = Model.normalizeHex(text, root.draftSecondaryHex)
                              root.loadSpecIntoStudio({
                                bgHex: root.draftBgHex,
                                accentHex: root.draftAccentHex,
                                secondaryHex: norm,
                                harmony: root.draftHarmony === "prism" ? "prism" : "dualtone",
                                colorCount: root.draftColorCount
                              }, root.draftShowWordmark, "", root.draftName, null, false)
                              if (root.autoApplyLive) root.applyLiveNow(true)
                            } else {
                              text = root.draftSecondaryHex
                            }
                          }
                          Keys.onEscapePressed: keyCatcher.forceActiveFocus()
                        }
                      }
                    }
                  }
                }
              }

              // TAB 3: Wallpapers
              ColumnLayout {
                anchors.fill: parent
                visible: root.activeTab === 3
                spacing: Style.space(8)

                Flickable {
                  id: wallpapersFlick
                  Layout.fillWidth: true
                  Layout.fillHeight: true
                  clip: true
                  contentWidth: width
                  contentHeight: wallpapersColumn.implicitHeight + Style.space(8)
                  boundsBehavior: Flickable.StopAtBounds

                  ColumnLayout {
                    id: wallpapersColumn
                    width: wallpapersFlick.width - Style.space(6)
                    spacing: Style.space(10)

                    PanelSectionHeader { text: strings.t("studio.wallpapers.saved") }

                    Text {
                      Layout.fillWidth: true
                      visible: !root.service || root.service.savedVariants.length === 0
                      textFormat: Text.PlainText
                      wrapMode: Text.WordWrap
                      text: strings.t("studio.wallpapers.savedEmpty")
                      color: Qt.darker(Commons.Color.popups.text, 1.4)
                      font.family: Style.font.family
                      font.pixelSize: Style.font.caption
                    }

                    Repeater {
                      model: root.service ? root.service.savedVariants : []
                      delegate: BorderSurface {
                        id: savedCard
                        required property var modelData
                        readonly property bool isCurrent: !!root.service && root.service.displayedBackground === savedCard.modelData.path
                        Layout.fillWidth: true
                        height: Style.space(54)
                        radius: Style.cornerRadius
                        color: savedCard.isCurrent ? Style.selectedFillFor(Commons.Color.popups.text, savedCard.modelData.lit) : Qt.rgba(1, 1, 1, 0.04)
                        borderSpec: Border.controlSpec(savedCard.isCurrent ? "selected" : "normal", Commons.Color.popups.text, savedCard.modelData.lit)

                        RowLayout {
                          anchors.fill: parent
                          anchors.margins: Style.space(8)
                          spacing: Style.space(10)

                          Rectangle {
                            width: Style.space(52); height: Style.space(32)
                            radius: Math.max(2, Style.cornerRadius / 2)
                            color: savedCard.modelData.bg
                            border.width: 1; border.color: savedCard.modelData.mid
                            Row {
                              anchors.centerIn: parent
                              spacing: 2
                              Rectangle { width: 7; height: 14; radius: 1; color: savedCard.modelData.dim }
                              Rectangle { width: 7; height: 14; radius: 1; color: savedCard.modelData.mid }
                              Rectangle { width: 7; height: 14; radius: 1; color: savedCard.modelData.lit }
                              Rectangle { width: 7; height: 14; radius: 1; color: savedCard.modelData.crest }
                            }
                          }

                          Column {
                            Layout.fillWidth: true
                            spacing: Style.space(2)
                            Text {
                              width: parent.width
                              textFormat: Text.PlainText
                              text: savedCard.modelData.name + (savedCard.isCurrent ? " · " + strings.t("studio.wallpapers.active") : "")
                              color: Commons.Color.popups.text
                              font.family: Style.font.family
                              font.pixelSize: Style.font.body
                              font.bold: savedCard.isCurrent
                              elide: Text.ElideRight
                            }
                            Text {
                              width: parent.width
                              textFormat: Text.PlainText
                              text: (savedCard.modelData.showWordmark ? (savedCard.modelData.wordmarkText || "OMARCHY") : strings.t("studio.cleanMode"))
                                + " · " + (savedCard.modelData.colorCount || 5) + "c · " + savedCard.modelData.lit
                              color: Qt.darker(Commons.Color.popups.text, 1.35)
                              font.family: Style.font.family
                              font.pixelSize: Style.font.caption
                              elide: Text.ElideRight
                            }
                          }

                          Button {
                            text: savedCard.isCurrent ? strings.t("studio.wallpapers.active") : strings.t("studio.wallpapers.use")
                            selected: savedCard.isCurrent
                            bordered: true
                            fontSize: Style.font.caption
                            onClicked: root.chooseSavedWallpaper(savedCard.modelData)
                          }
                          Button {
                            text: strings.t("studio.wallpapers.remix")
                            bordered: true
                            fontSize: Style.font.caption
                            onClicked: {
                              root.loadSpecIntoStudio(savedCard.modelData, savedCard.modelData.showWordmark, "", savedCard.modelData.name, savedCard.modelData.wordmarkText || "OMARCHY", true)
                              root.activeTab = 2
                            }
                          }
                          Button {
                            text: strings.t("studio.wallpapers.delete")
                            bordered: true
                            fontSize: Style.font.caption
                            onClicked: if (root.service) root.service.deleteSavedVariant(savedCard.modelData.id)
                          }
                        }
                      }
                    }

                    PanelSectionHeader { text: strings.t("studio.wallpapers.bundled") }

                    Repeater {
                      model: Model.BUNDLED_WALLPAPERS
                      delegate: BorderSurface {
                        id: bundledCard
                        required property var modelData
                        readonly property var preset: Model.presetById(bundledCard.modelData.presetId)
                        readonly property bool isCurrent: !!root.service && root.service.displayedBackground.endsWith("/" + bundledCard.modelData.file)
                        Layout.fillWidth: true
                        height: Style.space(50)
                        radius: Style.cornerRadius
                        color: bundledCard.isCurrent ? Style.selectedFillFor(Commons.Color.popups.text, bundledCard.preset ? bundledCard.preset.lit : Commons.Color.accent) : Qt.rgba(1, 1, 1, 0.04)
                        borderSpec: Border.controlSpec(bundledCard.isCurrent ? "selected" : "normal", Commons.Color.popups.text, bundledCard.preset ? bundledCard.preset.lit : Commons.Color.accent)

                        RowLayout {
                          anchors.fill: parent
                          anchors.margins: Style.space(8)
                          spacing: Style.space(10)

                          Rectangle {
                            width: Style.space(48); height: Style.space(30)
                            radius: Math.max(2, Style.cornerRadius / 2)
                            color: bundledCard.preset ? bundledCard.preset.bg : "#000000"
                            border.width: 1; border.color: bundledCard.preset ? bundledCard.preset.mid : "#4963a5"
                            Row {
                              anchors.centerIn: parent
                              spacing: 2
                              Rectangle { width: 7; height: 14; radius: 1; color: bundledCard.preset ? bundledCard.preset.dim : "#222e52" }
                              Rectangle { width: 7; height: 14; radius: 1; color: bundledCard.preset ? bundledCard.preset.mid : "#4963a5" }
                              Rectangle { width: 7; height: 14; radius: 1; color: bundledCard.preset ? bundledCard.preset.lit : "#7aa2f7" }
                              Rectangle { width: 7; height: 14; radius: 1; color: bundledCard.preset ? bundledCard.preset.crest : "#d6e2ff" }
                            }
                          }

                          Column {
                            Layout.fillWidth: true
                            spacing: Style.space(2)
                            Text {
                              width: parent.width
                              textFormat: Text.PlainText
                              text: bundledCard.modelData.name + (bundledCard.isCurrent ? " · " + strings.t("studio.wallpapers.active") : "")
                              color: Commons.Color.popups.text
                              font.family: Style.font.family
                              font.pixelSize: Style.font.body
                              font.bold: bundledCard.isCurrent
                              elide: Text.ElideRight
                            }
                            Text {
                              width: parent.width
                              textFormat: Text.PlainText
                              text: (bundledCard.modelData.showWordmark ? "OMARCHY" : strings.t("studio.cleanMode")) + " · " + bundledCard.modelData.file
                              color: Qt.darker(Commons.Color.popups.text, 1.35)
                              font.family: Style.font.family
                              font.pixelSize: Style.font.caption
                              elide: Text.ElideRight
                            }
                          }

                          Button {
                            text: bundledCard.isCurrent ? strings.t("studio.wallpapers.active") : strings.t("studio.wallpapers.use")
                            selected: bundledCard.isCurrent
                            bordered: true
                            fontSize: Style.font.caption
                            onClicked: root.chooseBundledWallpaper(bundledCard.modelData)
                          }
                          Button {
                            text: strings.t("studio.wallpapers.remix")
                            bordered: true
                            fontSize: Style.font.caption
                            onClicked: {
                              if (bundledCard.preset) root.loadSpecIntoStudio(bundledCard.preset, bundledCard.modelData.showWordmark, bundledCard.preset.id, bundledCard.modelData.name, "OMARCHY", true)
                              root.activeTab = 2
                            }
                          }
                        }
                      }
                    }
                  }
                }

                Button {
                  Layout.fillWidth: true
                  text: strings.t("studio.action.openPicker")
                  iconText: "\u{F02E9}"
                  bordered: true
                  onClicked: {
                    root.close()
                    if (root.service) root.service.openSelector()
                  }
                }
              }

              // TAB 4: Cohesive Targets & Plugins
              PluginsTab {
                anchors.fill: parent
                visible: root.activeTab === 4
                panelRoot: root
                strings: strings
              }
            }
          }
        }
      }
    }
  }
}
