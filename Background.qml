import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import qs.Commons as Commons
import qs.Ui as Ui
import "PixelFieldModel.js" as Model

Item {
  id: root

  property var shell: null
  property bool suspended: false
  readonly property string home: Quickshell.env("HOME")
  readonly property string configHome: home + "/.config/omarchy"
  readonly property string stateHome: home + "/.local/state"
  readonly property string currentBackgroundLink: stateHome + "/omarchy/current/background"
  readonly property string currentThemeBackgrounds: stateHome + "/omarchy/current/theme/backgrounds"
  readonly property string currentThemeNamePath: stateHome + "/omarchy/current/theme.name"
  readonly property string pluginStateDir: stateHome + "/omarchy/omx-base"
  readonly property string stateJsonPath: pluginStateDir + "/state.json"
  readonly property string variantsJsonPath: pluginStateDir + "/variants.json"

  property string currentThemeName: "omx-base"
  property string currentBackground: ""
  property string displayedBackground: ""
  property string incomingBackground: ""
  property string oldBackground: ""
  property string preparedBackground: ""
  property string lastTransitionPath: ""
  property var nativeSizes: ({})
  property var seenPathSignatures: ({})
  property var sizeQueue: []
  property bool finishingTransition: false
  property int backgroundVersion: 0
  property int reloadVersion: 0
  property int revealStartedVersion: -1
  property int pendingThemeVersion: -1
  property string pendingColorsRaw: ""
  property string pendingShellRaw: ""
  property real revealProgress: 1

  // Studio / palette extension & cohesive multi-target state
  property var liveOverrideSpec: null
  property string liveOverrideForPath: ""
  property string activePresetId: ""
  property string wordmarkOverride: "" // "", "on", "off"
  property string wordmarkTextOverride: ""
  property string preferredEtchMode: ""
  property bool syncTogether: false
  property var targets: ({ desktop: true, lockscreen: true, lukspage: true })
  property var targetSpecs: ({ desktop: null, lockscreen: null, lukspage: null })
  property var customVariations: []
  property var savedVariants: []
  property var variantByPath: ({})
  property bool busySavingWallpaper: false
  property int presetCycleIndex: 0

  // Companion plugin discovery & boot-splash state
  property bool lockscreenInstalled: false
  property bool lockscreenEnabled: false
  property bool lukspageInstalled: false
  property bool lukspageEnabled: false
  property bool lukspageBootHookActive: false
  property bool busyPluginAction: false
  property string pluginActionMessage: ""
  property bool pluginActionError: false

  signal variantSaved(var entry, bool ok, string errorMessage)
  signal variantDeleted(string variantId)
  signal pluginStateUpdated()

  readonly property bool sessionLocked: !!(root.shell && root.shell.sessionLocked)
  readonly property bool displaysBlanked: false

  readonly property bool desktopTargetEnabled: !root.targets || root.targets.desktop !== false
  readonly property var desktopTargetEntry: (!root.syncTogether && root.targetSpecs && root.targetSpecs.desktop)
    ? root.targetSpecs.desktop
    : null
  readonly property var activeVariantRecord: variantByPath[displayedBackground] || null
  readonly property var activeBundledMeta: Model.bundledMetaForPath(displayedBackground)
  readonly property string activeWordmarkText: {
    if (!desktopTargetEnabled) return "OMARCHY"
    if (desktopTargetEntry && desktopTargetEntry.wordmarkText) return Model.safeWordmarkText(desktopTargetEntry.wordmarkText)
    if (wordmarkTextOverride) return Model.safeWordmarkText(wordmarkTextOverride)
    if (activeVariantRecord && activeVariantRecord.wordmarkText) return Model.safeWordmarkText(activeVariantRecord.wordmarkText)
    return "OMARCHY"
  }
  readonly property string activeEtchMode: {
    if (!desktopTargetEnabled) return ""
    if (desktopTargetEntry && desktopTargetEntry.etchMode) return desktopTargetEntry.etchMode
    return preferredEtchMode
  }
  readonly property var activeOverridePaletteSpec: {
    if (!desktopTargetEnabled) return null
    if (!root.syncTogether) {
      if (desktopTargetEntry && desktopTargetEntry.paletteSpec) return desktopTargetEntry.paletteSpec
      if (activeVariantRecord) return activeVariantRecord
      if (activeBundledMeta) return Model.presetById(activeBundledMeta.presetId)
      return null
    }
    if (desktopTargetEntry && desktopTargetEntry.paletteSpec) return desktopTargetEntry.paletteSpec
    if (liveOverrideSpec && (!liveOverrideForPath || liveOverrideForPath === displayedBackground)) {
      return liveOverrideSpec
    }
    if (activeVariantRecord) return activeVariantRecord
    if (activeBundledMeta) return Model.presetById(activeBundledMeta.presetId)
    return null
  }
  readonly property string desktopAccentHex: {
    var s = specForTarget("desktop")
    return (s && s.paletteSpec && (s.paletteSpec.accentHex || s.paletteSpec.lit)) || activePalette.hexes[3] || "#7aa2f7"
  }
  readonly property string lockscreenAccentHex: {
    var s = specForTarget("lockscreen")
    return (s && s.paletteSpec && (s.paletteSpec.accentHex || s.paletteSpec.lit)) || activePalette.hexes[3] || "#7aa2f7"
  }
  readonly property string lukspageAccentHex: {
    var s = specForTarget("lukspage")
    return (s && s.paletteSpec && (s.paletteSpec.accentHex || s.paletteSpec.lit)) || activePalette.hexes[3] || "#7aa2f7"
  }
  readonly property var activePalette: Model.resolvePalette(
    currentThemeName,
    Commons.Color.background,
    Commons.Color.accent,
    Commons.Color.foreground,
    Commons.Color.urgent,
    activeOverridePaletteSpec
  )
  readonly property bool currentPixelFieldActive: isPixelField(displayedBackground)
  readonly property bool currentPixelFieldClean: isCleanPixelField(displayedBackground)

  readonly property bool ready: {
    if (isVideo(displayedBackground)) return true
    if (backgrounds.instances.length === 0) return false
    for (var panel of backgrounds.instances) {
      if (!panel.backgroundReady) return false
    }
    return true
  }

  function resolvedLocalPath(rel) {
    var u = String(Qt.resolvedUrl(rel))
    if (u.indexOf("file://") === 0) return decodeURIComponent(u.slice(7))
    return u
  }

  function isVideo(path) {
    return Commons.Util.isVideoPath(path)
  }

  function isPixelField(path) {
    var p = String(path || "")
    if (!p) return false
    if (variantByPath[p] !== undefined) return true
    if (Model.bundledMetaForPath(p) !== null) return true
    return /(?:^|\/)[0-9]*-?omx-base-(?:[a-z0-9-]+-)?(?:pixelfield|clean)\.(?:png|jpg|jpeg|webp)$/i.test(p)
  }

  function isCleanPixelField(path) {
    if (desktopTargetEnabled && desktopTargetEntry && desktopTargetEntry.showWordmark !== undefined) {
      return !desktopTargetEntry.showWordmark
    }
    if (desktopTargetEnabled) {
      if (wordmarkOverride === "off") return true
      if (wordmarkOverride === "on") return false
    }
    var p = String(path || "")
    var rec = variantByPath[p]
    if (rec && rec.showWordmark !== undefined) return !rec.showWordmark
    var meta = Model.bundledMetaForPath(p)
    if (meta) return !meta.showWordmark
    return /(?:^|\/)[0-9]*-?omx-base-(?:[a-z0-9-]+-)?clean\.(?:png|jpg|jpeg|webp)$/i.test(p)
  }

  function imageUrl(path) {
    return Commons.Util.fileUrl(path)
  }

  function panelForScreen(screen) {
    if (!screen) return null
    for (var panel of backgrounds.instances) {
      if (panel.screen && (panel.screen === screen || panel.screen.name === screen.name)) return panel
    }
    return null
  }

  function stillCacheEntry(screen, path, signature) {
    if (!screen || !path || !signature || suspended || isVideo(path) || isPixelField(path)) return null
    if (displayedBackground !== path) return null
    var meta = nativeSizes[path]
    if (!meta || !meta.signature || meta.signature !== signature) return null
    var panel = panelForScreen(screen)
    if (!panel || !panel.backgroundReady) return null
    var size = panel.decodeSize(path)
    if (size.width <= 0 || size.height <= 0) return null
    return {
      version: reloadVersion,
      width: size.width,
      height: size.height,
      ready: true
    }
  }

  function stillPending(screen, path, signature) {
    if (!screen || !path || suspended || isVideo(path) || isPixelField(path)) return false
    if (displayedBackground !== "" && displayedBackground !== path) return false
    var panel = panelForScreen(screen)
    if (!panel) return false
    if (displayedBackground === "") return readlinkProc.running
    if (panel.backgroundReady || panel.backgroundFailed) return false
    var meta = nativeSizes[path]
    if (meta === undefined) return sizeProbe.running || sizeQueue.indexOf(path) !== -1
    if (signature && (!meta.signature || meta.signature !== signature)) return false
    var size = panel.decodeSize(path)
    return size.width > 0 && size.height > 0
  }

  function refreshBackground() {
    if (!readlinkProc.running) readlinkProc.running = true
  }

  property string failedBackground: ""
  property int recoverVersion: -1

  function recoverBackground(failedPath) {
    if (!failedPath || failedPath !== displayedBackground) return
    failedBackground = failedPath
    if (recoverProc.running) return
    recoverVersion = backgroundVersion
    recoverProc.running = true
  }

  function finishRecovery(path) {
    path = String(path || "").trim()
    var failedPath = failedBackground
    failedBackground = ""
    if (recoverVersion !== backgroundVersion) {
      recoverBackground(failedPath)
      return
    }
    if (!path || path === failedPath) return
    setBackground(path, true)
  }

  function setBackground(path, instant) {
    if (instant) reloadVersion += 1
    transitionBackground("", path, path, instant, instant)
  }

  function transitionBackground(fromPath, path, finalPath, instant, force) {
    path = String(path || "").trim()
    finalPath = String(finalPath || path).trim()
    fromPath = String(fromPath || "").trim()
    if (!path || (!force && finalPath === currentBackground)) return
    if (liveOverrideForPath && finalPath !== liveOverrideForPath) {
      liveOverrideSpec = null
      liveOverrideForPath = ""
      wordmarkOverride = ""
      wordmarkTextOverride = ""
      persistStateJson()
    }
    if (path !== preparedBackground) preparedBackground = ""
    preparedBackgroundTimer.stop()
    lastTransitionPath = path
    requestNativeSize(path)
    requestNativeSize(fromPath || displayedBackground)
    requestNativeSize(finalPath)
    currentBackground = finalPath
    backgroundVersion += 1
    failedBackground = ""
    revealStartedVersion = -1

    if (!instant && !root.suspended && displayedBackground && isVideo(path) && !isVideo(displayedBackground)) return

    revealAnimation.stop()
    revealGraceTimer.stop()
    finishingTransition = false

    if (instant || !displayedBackground || isVideo(path) || isVideo(displayedBackground)) {
      oldBackground = ""
      incomingBackground = ""
      preparedBackground = ""
      displayedBackground = finalPath
      revealProgress = 1
      return
    }

    oldBackground = fromPath || displayedBackground
    incomingBackground = path
    revealProgress = 0
  }

  function setPendingTheme(colorsB64, shellB64) {
    pendingColorsRaw = Commons.Util.decodeBase64(colorsB64)
    pendingShellRaw = Commons.Util.decodeBase64(shellB64)
    pendingThemeVersion = backgroundVersion
    pendingThemeFallbackTimer.restart()
  }

  function applyPendingTheme() {
    if (pendingThemeVersion < 0) return
    pendingThemeFallbackTimer.stop()
    Commons.Color.loadColors(pendingColorsRaw)
    Commons.Color.loadShell(pendingShellRaw)
    Commons.Style.scheduleRefresh()
    pendingThemeVersion = -1
    pendingColorsRaw = ""
    pendingShellRaw = ""
  }

  function transitionBackgroundWithTheme(fromPath, path, finalPath, colorsB64, shellB64) {
    transitionBackground(fromPath, path, finalPath, false, true)
    setPendingTheme(colorsB64, shellB64)
    if (!incomingBackground || revealProgress >= 1) applyPendingTheme()
  }

  function startReveal(panel) {
    if (!incomingBackground) return
    if (revealStartedVersion === backgroundVersion) {
      panel.maskReady = true
      return
    }
    for (var other of backgrounds.instances) {
      if (!other.incomingReady()) {
        revealGraceTimer.start()
        return
      }
    }
    beginReveal()
  }

  function beginReveal() {
    if (!incomingBackground || revealStartedVersion === backgroundVersion) return
    revealGraceTimer.stop()
    revealStartedVersion = backgroundVersion
    for (var panel of backgrounds.instances) {
      if (panel.incomingReady()) panel.maskReady = true
    }
    applyPendingTheme()
    revealAnimation.restart()
  }

  function maybeFinishTransition() {
    if (!finishingTransition || !ready) return
    incomingBackground = ""
    oldBackground = ""
    preparedBackground = ""
    finishingTransition = false
    pruneNativeSizes()
  }

  onReadyChanged: maybeFinishTransition()

  function prepareBackground(path) {
    path = String(path || "").trim()
    if (!path || isVideo(path) || path === lastTransitionPath || path === displayedBackground) return
    requestNativeSize(path)
    preparedBackground = path
    preparedBackgroundTimer.restart()
  }

  function requestNativeSize(path) {
    if (!path || String(path).charAt(0) !== "/" || isVideo(path) || nativeSizes[path] !== undefined || sizeQueue.indexOf(path) !== -1) return
    sizeQueue = sizeQueue.concat([path])
    probeNextSize()
  }

  function probeNextSize() {
    if (sizeProbe.running || sizeQueue.length === 0) return
    sizeProbe.path = sizeQueue[0]
    sizeProbe.command = [
      "bash", "-c",
      "dims=$(magick identify -ping -format '%w %h' -- \"$1\" 2>/dev/null) || dims=''; sig=$(stat -Lc '%y:%s:%i' -- \"$1\" 2>/dev/null) || sig=''; printf '%s\\n%s\\n' \"$dims\" \"$sig\"",
      "_", sizeProbe.path
    ]
    sizeProbe.running = true
  }

  function pruneNativeSizes() {
    var kept = {}
    var paths = [displayedBackground, incomingBackground, oldBackground, preparedBackground]
    for (var i = 0; i < paths.length; i++) {
      if (paths[i] && nativeSizes[paths[i]] !== undefined) kept[paths[i]] = nativeSizes[paths[i]]
    }
    nativeSizes = kept
  }

  function openSelector() {
    var payload = JSON.stringify({ source: "backgrounds" })
    if (!root.shell || !root.shell.summon("omarchy.image-picker", payload))
      Commons.Util.execArgv(["omarchy-shell", "shell", "summon", "omarchy.image-picker", payload])
  }

  function openThemeSwitcher() {
    var payload = JSON.stringify({ source: "themes" })
    if (!root.shell || !root.shell.summon("omarchy.image-picker", payload))
      Commons.Util.execArgv(["omarchy-shell", "shell", "summon", "omarchy.image-picker", payload])
  }

  function openStudio() {
    if (!root.shell || !root.shell.summon("linuxfruitsaladai.omx-base-bg", ""))
      Commons.Util.execArgv(["omarchy-shell", "shell", "summon", "linuxfruitsaladai.omx-base-bg"])
  }

  // ---- Studio & Variant Persistence ----------------------------------------

  function sanitizeTargetSpecEntry(raw) {
    if (!raw || typeof raw !== "object") return null
    var rawSpec = raw.paletteSpec && typeof raw.paletteSpec === "object" ? raw.paletteSpec : (raw.lit || raw.accentHex || Array.isArray(raw.stops) ? raw : null)
    var pal = rawSpec ? Model.buildPaletteObject(rawSpec, Commons.Color.urgent).spec : null
    var em = String(raw.etchMode || "")
    return {
      paletteSpec: pal,
      showWordmark: raw.showWordmark !== false,
      wordmarkText: Model.safeWordmarkText(raw.wordmarkText || "OMARCHY"),
      etchMode: Model.ETCH_MODES.indexOf(em) !== -1 ? em : "",
      presetId: String(raw.presetId || "")
    }
  }

  function sanitizeCustomVariationEntry(item, idx) {
    if (!item || typeof item !== "object") return null
    var pal = Model.buildPaletteObject(item, Commons.Color.urgent).spec
    return {
      id: String(item.id || ("custom-" + idx)),
      name: Model.safePlainText(item.name || Model.perceptualColorName(pal.accentHex), 48),
      category: String(item.category || "spectrum"),
      bg: pal.bg,
      dim: pal.dim,
      mid: pal.mid,
      lit: pal.lit,
      hover: pal.hover,
      crest: pal.crest,
      bgHex: pal.bgHex,
      accentHex: pal.accentHex,
      secondaryHex: pal.secondaryHex,
      harmony: pal.harmony,
      colorCount: pal.colorCount,
      stops: pal.stops,
      contrast: Model.wcagContrastRatio(pal.bgHex, pal.lit),
      oklchLabel: Model.perceptualColorName(pal.accentHex)
    }
  }

  function loadStateJson(raw) {
    var txt = String(raw || "").trim()
    if (!txt) return
    try {
      var parsed = JSON.parse(txt)
      if (!parsed || typeof parsed !== "object") return
      if (parsed.liveOverrideSpec && typeof parsed.liveOverrideSpec === "object") {
        liveOverrideSpec = Model.buildPaletteObject(parsed.liveOverrideSpec, Commons.Color.urgent).spec
      } else {
        liveOverrideSpec = null
      }
      liveOverrideForPath = String(parsed.liveOverrideForPath || "")
      activePresetId = String(parsed.activePresetId || "")
      var wm = String(parsed.wordmarkOverride || "")
      wordmarkOverride = (wm === "on" || wm === "off") ? wm : ""
      var wmt = String(parsed.wordmarkTextOverride || "")
      wordmarkTextOverride = wmt ? Model.safeWordmarkText(wmt) : ""
      var em = String(parsed.preferredEtchMode || "")
      preferredEtchMode = Model.ETCH_MODES.indexOf(em) !== -1 ? em : ""
      if (parsed.syncTogether !== undefined) syncTogether = parsed.syncTogether !== false
      if (parsed.targets && typeof parsed.targets === "object") {
        targets = {
          desktop: parsed.targets.desktop !== false,
          lockscreen: parsed.targets.lockscreen !== false,
          lukspage: parsed.targets.lukspage !== false
        }
      }
      if (parsed.targetSpecs && typeof parsed.targetSpecs === "object") {
        targetSpecs = {
          desktop: sanitizeTargetSpecEntry(parsed.targetSpecs.desktop),
          lockscreen: sanitizeTargetSpecEntry(parsed.targetSpecs.lockscreen),
          lukspage: sanitizeTargetSpecEntry(parsed.targetSpecs.lukspage)
        }
      }
      if (Array.isArray(parsed.customVariations)) {
        var cv = []
        for (var ci = 0; ci < parsed.customVariations.length && cv.length < 120; ci++) {
          var cleanCv = sanitizeCustomVariationEntry(parsed.customVariations[ci], ci)
          if (cleanCv) cv.push(cleanCv)
        }
        customVariations = cv
      }
    } catch (e) {}
  }

  function loadVariantsJson(raw) {
    var txt = String(raw || "").trim()
    if (!txt) {
      savedVariants = []
      variantByPath = ({})
      return
    }
    try {
      var parsed = JSON.parse(txt)
      if (!Array.isArray(parsed)) return
      var cleaned = []
      var map = ({})
      for (var i = 0; i < parsed.length && cleaned.length < 120; i++) {
        var item = parsed[i]
        if (!item || typeof item !== "object" || !item.path) continue
        var pal = Model.buildPaletteObject(item, Commons.Color.urgent).spec
        var entry = {
          id: String(item.id || item.slug || ("v-" + i)),
          name: Model.safePlainText(item.name || "Custom Variant", 48),
          slug: Model.sanitizeVariantSlug(item.slug || item.name || "variant"),
          path: String(item.path),
          theme: String(item.theme || currentThemeName || "omx-base"),
          showWordmark: item.showWordmark !== false,
          wordmarkText: Model.safeWordmarkText(item.wordmarkText || "OMARCHY"),
          bg: pal.bg,
          dim: pal.dim,
          mid: pal.mid,
          lit: pal.lit,
          hover: pal.hover,
          crest: pal.crest,
          bgHex: pal.bgHex,
          accentHex: pal.accentHex,
          secondaryHex: pal.secondaryHex,
          harmony: pal.harmony,
          colorCount: pal.colorCount,
          stops: pal.stops,
          createdAt: String(item.createdAt || "")
        }
        cleaned.push(entry)
        map[entry.path] = entry
      }
      savedVariants = cleaned
      variantByPath = map
    } catch (e) {}
  }

  function writeJsonAtomic(filePath, payloadObj) {
    var jsonStr = JSON.stringify(payloadObj, null, 2)
    Commons.Util.execArgv([
      "python3", "-c",
      "import os, sys; p=sys.argv[1]; d=os.path.dirname(p); os.makedirs(d, exist_ok=True); t=p+'.tmp'; open(t,'w').write(sys.argv[2]); os.replace(t,p)",
      filePath, jsonStr
    ])
  }

  function persistStateJson() {
    writeJsonAtomic(stateJsonPath, {
      syncTogether: syncTogether,
      targets: targets,
      liveOverrideSpec: liveOverrideSpec,
      liveOverrideForPath: liveOverrideForPath,
      activePresetId: activePresetId,
      wordmarkOverride: wordmarkOverride,
      wordmarkTextOverride: wordmarkTextOverride,
      preferredEtchMode: preferredEtchMode,
      targetSpecs: targetSpecs,
      customVariations: customVariations
    })
  }

  function persistVariantsJson(list) {
    writeJsonAtomic(variantsJsonPath, list)
  }

  function _hex6Bare(hex, fallback) {
    return Model.normalizeHex(hex, fallback).replace("#", "").toLowerCase()
  }

  function syncLuksSplashColors(pal, interactive) {
    if (!pal) return
    var bg6 = _hex6Bare(pal.bgHex || pal.bg, "#000000")
    var fg6 = _hex6Bare(pal.crest || pal.hover || pal.lit, "#dce4ff")
    var acc6 = _hex6Bare(pal.accentHex || pal.lit, "#7aa2f7")
    var err6 = _hex6Bare(Model.rgbToHex(Model.colorObjToRgb(Commons.Color.urgent)), "#f7768e")
    var script = interactive
      ? 'if command -v omarchy-theme-set-splash-colors >/dev/null 2>&1; then omarchy-theme-set-splash-colors "$1" "$2" "$3" "$4"; fi'
      : 'if command -v omarchy-theme-set-splash-colors >/dev/null 2>&1 && sudo -n -l -l /usr/bin/omarchy-theme-set-splash-colors "$1" "$2" "$3" "$4" 2>/dev/null | grep -q "!authenticate"; then sudo /usr/bin/omarchy-theme-set-splash-colors "$1" "$2" "$3" "$4" >/dev/null 2>&1 || true; fi'
    Commons.Util.execArgv(["bash", "-c", script, "_", bg6, fg6, acc6, err6])
  }

  function applyLivePalette(spec, showWordmark, presetId, etchMode, wmText, targetScope) {
    var pal = Model.buildPaletteObject(spec, Commons.Color.urgent).spec
    var scope = String(targetScope || (syncTogether ? "all" : "desktop"))
    var wmBool = (showWordmark !== undefined && showWordmark !== null) ? !!showWordmark : !currentPixelFieldClean
    var safeWm = (wmText !== undefined && wmText !== null) ? Model.safeWordmarkText(wmText) : activeWordmarkText
    var safeEtch = (etchMode && Model.ETCH_MODES.indexOf(etchMode) !== -1) ? etchMode : (preferredEtchMode || "laseretch")
    var pId = String(presetId || "")

    if (scope === "all" || syncTogether) {
      liveOverrideSpec = pal
      liveOverrideForPath = displayedBackground
      activePresetId = pId
      if (showWordmark !== undefined && showWordmark !== null) {
        wordmarkOverride = wmBool ? "on" : "off"
      }
      if (wmText !== undefined && wmText !== null) {
        wordmarkTextOverride = safeWm
      }
      if (etchMode && Model.ETCH_MODES.indexOf(etchMode) !== -1) {
        preferredEtchMode = safeEtch
      }
      var nextSpecs = Object.assign({}, targetSpecs)
      if (targets.desktop) nextSpecs.desktop = { paletteSpec: pal, showWordmark: wmBool, wordmarkText: safeWm, etchMode: safeEtch, presetId: pId }
      if (targets.lockscreen) nextSpecs.lockscreen = { paletteSpec: pal, showWordmark: wmBool, wordmarkText: safeWm, etchMode: safeEtch, presetId: pId }
      if (targets.lukspage) nextSpecs.lukspage = { paletteSpec: pal, showWordmark: wmBool, wordmarkText: safeWm, etchMode: safeEtch, presetId: pId }
      targetSpecs = nextSpecs
      persistStateJson()
      if (targets.desktop && !currentPixelFieldActive) {
        var fallbackAll = bundledWallpaperPath("1-omx-base-pixelfield.png")
        if (fallbackAll) chooseWallpaper(fallbackAll, true)
      }
      if (targets.lukspage) syncLuksSplashColors(pal, false)
    } else {
      var perTarget = Object.assign({}, targetSpecs)
      perTarget[scope] = {
        paletteSpec: pal,
        showWordmark: wmBool,
        wordmarkText: safeWm,
        etchMode: safeEtch,
        presetId: pId
      }
      targetSpecs = perTarget
      if (scope === "desktop") {
        liveOverrideSpec = pal
        liveOverrideForPath = displayedBackground
        activePresetId = pId
        wordmarkOverride = wmBool ? "on" : "off"
        wordmarkTextOverride = safeWm
        preferredEtchMode = safeEtch
      }
      persistStateJson()
      if (scope === "desktop" && targets.desktop && !currentPixelFieldActive) {
        var fallbackSingle = bundledWallpaperPath("1-omx-base-pixelfield.png")
        if (fallbackSingle) chooseWallpaper(fallbackSingle, true)
      }
      if (scope === "lukspage") syncLuksSplashColors(pal, false)
    }
  }

  function specForTarget(targetKey) {
    var t = String(targetKey || "desktop")
    if (!syncTogether) {
      if (targetSpecs && targetSpecs[t] && targetSpecs[t].paletteSpec) {
        return targetSpecs[t]
      }
      if (t === "desktop") {
        var deskSpec = null
        if (activeVariantRecord) deskSpec = activeVariantRecord
        else if (activeBundledMeta) deskSpec = Model.presetById(activeBundledMeta.presetId)
        else deskSpec = Model.paletteSpecFromThemePreset(currentThemeName, Commons.Color.background, Commons.Color.accent, Commons.Color.foreground)
        return {
          paletteSpec: deskSpec,
          showWordmark: !currentPixelFieldClean,
          wordmarkText: activeWordmarkText,
          etchMode: activeEtchMode || "laseretch",
          presetId: activePresetId
        }
      }
      return {
        paletteSpec: Model.paletteSpecFromThemePreset(currentThemeName, Commons.Color.background, Commons.Color.accent, Commons.Color.foreground),
        showWordmark: true,
        wordmarkText: "OMARCHY",
        etchMode: "laseretch",
        presetId: ""
      }
    }
    if (liveOverrideSpec) {
      return {
        paletteSpec: liveOverrideSpec,
        showWordmark: wordmarkOverride !== "off",
        wordmarkText: activeWordmarkText,
        etchMode: preferredEtchMode || "laseretch",
        presetId: activePresetId
      }
    }
    return {
      paletteSpec: activePalette && activePalette.spec ? activePalette.spec : null,
      showWordmark: !currentPixelFieldClean,
      wordmarkText: activeWordmarkText,
      etchMode: preferredEtchMode || "laseretch",
      presetId: activePresetId
    }
  }

  function setSyncTogether(enabled) {
    syncTogether = !!enabled
    persistStateJson()
  }

  function setTargetEnabled(targetName, enabled) {
    var t = String(targetName || "")
    if (t !== "desktop" && t !== "lockscreen" && t !== "lukspage") return
    var next = Object.assign({}, targets)
    next[t] = !!enabled
    targets = next
    persistStateJson()
  }

  function copyTargetSettings(fromTarget, toTarget) {
    var src = specForTarget(fromTarget)
    if (!src || !src.paletteSpec) return
    applyLivePalette(src.paletteSpec, src.showWordmark, src.presetId, src.etchMode, src.wordmarkText, toTarget)
  }

  function addCustomVariation(spec, customName) {
    if (!spec) return null
    var pal = Model.buildPaletteObject(spec, Commons.Color.urgent).spec
    var name = Model.safePlainText(customName || spec.name || Model.perceptualColorName(pal.accentHex), 48)
    var id = "custom-" + Date.now().toString(36) + "-" + Math.floor(Math.random() * 1000)
    var entry = sanitizeCustomVariationEntry({
      id: id,
      name: name,
      category: spec.category || "spectrum",
      bg: pal.bg, dim: pal.dim, mid: pal.mid, lit: pal.lit, hover: pal.hover, crest: pal.crest,
      bgHex: pal.bgHex, accentHex: pal.accentHex, secondaryHex: pal.secondaryHex,
      harmony: pal.harmony, colorCount: pal.colorCount, stops: pal.stops
    }, 0)
    var next = [entry].concat(customVariations || []).slice(0, 120)
    customVariations = next
    persistStateJson()
    return entry
  }

  function removeCustomVariation(id) {
    customVariations = (customVariations || []).filter(function(v) { return v.id !== id })
    persistStateJson()
  }

  function clearLiveOverride(targetScope) {
    var scope = String(targetScope || (syncTogether ? "all" : "desktop"))
    if (scope === "all" || syncTogether) {
      liveOverrideSpec = null
      liveOverrideForPath = ""
      activePresetId = ""
      wordmarkOverride = ""
      wordmarkTextOverride = ""
      preferredEtchMode = ""
      targetSpecs = ({ desktop: null, lockscreen: null, lukspage: null })
    } else {
      var perTarget = Object.assign({}, targetSpecs)
      perTarget[scope] = null
      targetSpecs = perTarget
      if (scope === "desktop") {
        liveOverrideSpec = null
        liveOverrideForPath = ""
        activePresetId = ""
        wordmarkOverride = ""
        wordmarkTextOverride = ""
        preferredEtchMode = ""
      }
    }
    persistStateJson()
  }

  function refreshPluginStates() {
    if (!pluginProbeProc.running) pluginProbeProc.running = true
  }

  function installOrEnableSubPlugin(which, enableAfter) {
    if (busyPluginAction) return
    var lockSrc = resolvedLocalPath("plugins/omx-lockscreen-lfs")
    var luksSrc = resolvedLocalPath("plugins/omx-lukspage")
    var lockDest = configHome + "/plugins/linuxfruitsaladai.omx-lockscreen-lfs"
    var luksDest = configHome + "/plugins/linuxfruitsaladai.omx-lukspage"
    var doLock = (which === "lockscreen" || which === "both") ? "1" : "0"
    var doLuks = (which === "lukspage" || which === "both") ? "1" : "0"
    var doEnable = enableAfter ? "1" : "0"
    var script = [
      'set -euo pipefail',
      'STAGE_DIRS=()',
      'cleanup() {',
      '  local d',
      '  for d in "${STAGE_DIRS[@]}"; do',
      '    if [[ -n "$d" && -d "$d" ]]; then rm -rf "$d"; fi',
      '  done',
      '}',
      'trap cleanup EXIT',
      'stage_missing_plugin() {',
      '  local src="$1" dest="$2"',
      '  if [[ -L "$dest" || -e "$dest" ]]; then',
      '    if [[ -f "$dest/manifest.json" ]]; then',
      '      omarchy plugin validate "$dest" >/dev/null',
      '      return 0',
      '    fi',
      '    echo "Existing path at $dest has no manifest.json; leaving intact" >&2',
      '    return 1',
      '  fi',
      '  [[ -f "$src/manifest.json" ]] || { echo "Missing bundled plugin at $src" >&2; return 1; }',
      '  local parent stage_dir',
      '  parent="$(dirname "$dest")"',
      '  mkdir -p "$parent"',
      '  stage_dir="$(mktemp -d "$parent/.omx-stage.XXXXXX")"',
      '  STAGE_DIRS+=("$stage_dir")',
      '  for f in "$src"/*; do',
      '    local b; b="$(basename "$f")"',
      '    [[ "$b" == ".git" || "$b" == "assets" || "$b" == "preview.png" ]] && continue',
      '    cp -a "$f" "$stage_dir/$b"',
      '  done',
      '  if ! omarchy plugin validate "$stage_dir" >/dev/null; then return 1; fi',
      '  mv -T "$stage_dir" "$dest"',
      '}',
      'if [[ "$1" == "1" ]]; then stage_missing_plugin "$4" "$5"; fi',
      'if [[ "$2" == "1" ]]; then stage_missing_plugin "$6" "$7"; fi',
      'omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true',
      'if [[ "$3" == "1" ]]; then',
      '  if [[ "$1" == "1" ]]; then omarchy plugin enable linuxfruitsaladai.omx-lockscreen-lfs >/dev/null; fi',
      '  if [[ "$2" == "1" ]]; then omarchy plugin enable linuxfruitsaladai.omx-lukspage >/dev/null; fi',
      'fi',
      'echo "OK"'
    ].join("\n")
    busyPluginAction = true
    pluginActionError = false
    pluginActionMessage = ""
    pluginActionProc.command = ["bash", "-c", script, "_", doLock, doLuks, doEnable, lockSrc, lockDest, luksSrc, luksDest]
    pluginActionProc.running = true
  }

  function setSubPluginEnabled(pluginId, enabled) {
    if (busyPluginAction) return
    var action = enabled ? "enable" : "disable"
    busyPluginAction = true
    pluginActionError = false
    pluginActionMessage = ""
    pluginActionProc.command = ["omarchy", "plugin", action, String(pluginId)]
    pluginActionProc.running = true
  }

  function previewLockScreen() {
    Commons.Util.execArgv(["omarchy-shell", "lock", "preview"])
  }

  function previewLuksPage() {
    var installedPreview = configHome + "/plugins/linuxfruitsaladai.omx-lukspage/preview.sh"
    var bundledPreview = resolvedLocalPath("plugins/omx-lukspage/preview.sh")
    Commons.Util.execArgv(["bash", "-c", 'if [[ -x "$1" ]]; then exec bash "$1"; else exec bash "$2"; fi', "_", installedPreview, bundledPreview])
  }

  function toggleWordmarkMode() {
    var nextShow = currentPixelFieldClean
    wordmarkOverride = nextShow ? "on" : "off"
    persistStateJson()
  }

  function cycleBundledPreset() {
    var presets = Model.ALL_COLOR_VARIATIONS
    if (!presets || presets.length === 0) return
    presetCycleIndex = (presetCycleIndex + 1) % presets.length
    var chosen = presets[presetCycleIndex]
    applyLivePalette(chosen, !currentPixelFieldClean, chosen.id, "")
  }

  function bundledWallpaperPath(fileName) {
    // Prefer active theme backgrounds if present, otherwise plugin's own backgrounds/
    var pluginBg = resolvedLocalPath("backgrounds/" + fileName)
    return pluginBg
  }

  function safeThemeSlug() {
    var t = String(currentThemeName || "omx-base").trim().toLowerCase().replace(/\s+/g, "-")
    if (!/^[a-z0-9_][a-z0-9._+-]*$/.test(t)) return "omx-base"
    return t
  }

  function saveVariantWallpaper(name, spec, showWordmark, setImmediately, wmText) {
    if (busySavingWallpaper) return false
    var cleanName = Model.safePlainText(name || "Custom Variant", 48)
    if (!cleanName) cleanName = "Custom Variant"
    var slug = Model.sanitizeVariantSlug(cleanName)
    var themeSlug = safeThemeSlug()
    var suffix = showWordmark ? "-pixelfield.png" : "-clean.png"
    var outDir = configHome + "/backgrounds/" + themeSlug
    var outPath = outDir + "/omx-base-" + slug + suffix
    var pal = Model.buildPaletteObject(spec, Commons.Color.urgent).spec
    var safeText = Model.safeWordmarkText(wmText || wordmarkTextOverride || "OMARCHY")
    var scriptPath = resolvedLocalPath("render_wallpaper.py")

    pendingSaveMeta = {
      id: "omx-base-" + slug + (showWordmark ? "-wm" : "-cl"),
      name: cleanName,
      slug: slug,
      path: outPath,
      theme: themeSlug,
      showWordmark: !!showWordmark,
      wordmarkText: safeText,
      bg: pal.bg,
      dim: pal.dim,
      mid: pal.mid,
      lit: pal.lit,
      hover: pal.hover,
      crest: pal.crest,
      bgHex: pal.bgHex,
      accentHex: pal.accentHex,
      secondaryHex: pal.secondaryHex,
      harmony: pal.harmony,
      colorCount: pal.colorCount,
      stops: pal.stops,
      createdAt: new Date().toISOString(),
      setImmediately: !!setImmediately
    }

    busySavingWallpaper = true
    saveWallpaperProc.command = [
      "python3", scriptPath,
      "--bg", pal.bg,
      "--stops", (pal.stops || []).join(","),
      "--wordmark", showWordmark ? "1" : "0",
      "--text", safeText,
      "--out", outPath
    ]
    saveWallpaperProc.running = true
    return true
  }

  property var pendingSaveMeta: null

  function chooseWallpaper(path, preserveLiveOverride) {
    path = String(path || "").trim()
    if (!path) return
    if (!preserveLiveOverride) {
      liveOverrideSpec = null
      liveOverrideForPath = ""
      wordmarkOverride = ""
      wordmarkTextOverride = ""
      persistStateJson()
    } else {
      liveOverrideForPath = path
      persistStateJson()
    }
    bgSetProc.command = [
      "bash", "-c",
      'if command -v omarchy-theme-bg-set >/dev/null 2>&1; then omarchy-theme-bg-set "$1"; fi',
      "_", path
    ]
    bgSetProc.running = true
    setBackground(path, false)
  }

  function deleteSavedVariant(variantId) {
    var list = savedVariants.slice()
    var next = []
    var removed = null
    for (var i = 0; i < list.length; i++) {
      if (list[i].id === variantId) removed = list[i]
      else next.push(list[i])
    }
    if (!removed) return false
    var bgPrefix = configHome + "/backgrounds/"
    if (removed.path && removed.path.indexOf(bgPrefix) === 0 && removed.path.indexOf("..") === -1) {
      Commons.Util.execArgv(["rm", "-f", "--", removed.path])
    }
    savedVariants = next
    var map = ({})
    for (var j = 0; j < next.length; j++) map[next[j].path] = next[j]
    variantByPath = map
    persistVariantsJson(next)
    variantDeleted(variantId)
    return true
  }

  FileView {
    path: root.currentThemeNamePath
    watchChanges: true
    printErrors: false
    onLoaded: root.currentThemeName = String(text() || "").trim() || "omx-base"
    onFileChanged: reload()
  }

  FileView {
    path: root.stateJsonPath
    watchChanges: true
    printErrors: false
    onLoaded: root.loadStateJson(text())
    onFileChanged: reload()
  }

  FileView {
    path: root.variantsJsonPath
    watchChanges: true
    printErrors: false
    onLoaded: root.loadVariantsJson(text())
    onFileChanged: reload()
  }

  Process {
    id: saveWallpaperProc
    stderr: StdioCollector { id: saveWallpaperErr }
    onExited: function(exitCode) {
      root.busySavingWallpaper = false
      var meta = root.pendingSaveMeta
      root.pendingSaveMeta = null
      if (!meta) return
      if (exitCode !== 0) {
        root.variantSaved(meta, false, String(saveWallpaperErr.text || "Failed to render wallpaper").trim())
        return
      }
      var setNow = meta.setImmediately
      delete meta.setImmediately
      var list = root.savedVariants.slice()
      var replaced = false
      for (var i = 0; i < list.length; i++) {
        if (list[i].path === meta.path || list[i].id === meta.id) {
          list[i] = meta
          replaced = true
          break
        }
      }
      if (!replaced) list.unshift(meta)
      root.savedVariants = list
      var map = ({})
      for (var j = 0; j < list.length; j++) map[list[j].path] = list[j]
      root.variantByPath = map
      root.persistVariantsJson(list)
      if (setNow) root.chooseWallpaper(meta.path, false)
      root.variantSaved(meta, true, "")
    }
  }

  Process {
    id: bgSetProc
  }

  Process {
    id: pluginProbeProc
    command: [
      "bash", "-c",
      'plugins_json=$(omarchy plugin list --json 2>/dev/null || echo "[]"); ' +
      'hook=0; [[ -f /etc/initcpio/install/omx-lukspage && -f /etc/mkinitcpio.conf.d/zz-omx-lukspage.conf && -f /usr/local/share/omx-lukspage/SHA256SUMS ]] && hook=1; ' +
      'jq -nc --argjson list "$plugins_json" --argjson hook "$hook" \'' +
      '{lockInstalled:(any($list[]; .id=="linuxfruitsaladai.omx-lockscreen-lfs")), ' +
      'lockEnabled:(any($list[]; .id=="linuxfruitsaladai.omx-lockscreen-lfs" and .enabled)), ' +
      'luksInstalled:(any($list[]; .id=="linuxfruitsaladai.omx-lukspage")), ' +
      'luksEnabled:(any($list[]; .id=="linuxfruitsaladai.omx-lukspage" and .enabled)), ' +
      'luksBootHook:($hook==1)}\''
    ]
    stdout: StdioCollector { id: pluginProbeOut; waitForEnd: true }
    onExited: function(exitCode) {
      if (exitCode !== 0) return
      try {
        var info = JSON.parse(String(pluginProbeOut.text || "{}"))
        root.lockscreenInstalled = !!info.lockInstalled
        root.lockscreenEnabled = !!info.lockEnabled
        root.lukspageInstalled = !!info.luksInstalled
        root.lukspageEnabled = !!info.luksEnabled
        root.lukspageBootHookActive = !!info.luksBootHook
        root.pluginStateUpdated()
      } catch (e) {}
    }
  }

  Process {
    id: pluginActionProc
    stderr: StdioCollector { id: pluginActionErr; waitForEnd: true }
    onExited: function(exitCode) {
      root.busyPluginAction = false
      if (exitCode !== 0) {
        root.pluginActionError = true
        root.pluginActionMessage = Model.safePlainText(String(pluginActionErr.text || "Plugin action failed"), 90)
      } else {
        root.pluginActionError = false
        root.pluginActionMessage = "Plugin state updated"
      }
      root.refreshPluginStates()
    }
  }

  Process {
    id: sizeProbe
    property string path: ""
    stdout: StdioCollector { id: sizeProbeOut }
    onExited: function(exitCode) {
      var lines = String(sizeProbeOut.text || "").split("\n")
      var parts = String(lines[0] || "").trim().split(/\s+/)
      var signature = String(lines[1] || "").trim()
      var width = exitCode === 0 ? parseInt(parts[0], 10) : 0
      var height = exitCode === 0 ? parseInt(parts[1], 10) : 0
      var known = Object.assign({}, root.nativeSizes)
      var probedSig = exitCode === 0 ? signature : ""
      if (probedSig && path.indexOf("/background-transitions/") === -1) {
        var prevSig = root.seenPathSignatures[path]
        if (prevSig !== undefined && prevSig !== probedSig) root.reloadVersion += 1
        root.seenPathSignatures[path] = probedSig
      }
      known[path] = {
        width: width > 0 ? width : 0,
        height: height > 0 ? height : 0,
        signature: probedSig
      }
      root.nativeSizes = known
      root.sizeQueue = root.sizeQueue.filter(function(queued) { return queued !== sizeProbe.path })
      root.probeNextSize()
    }
  }

  Process {
    id: readlinkProc
    command: ["readlink", "-f", root.currentBackgroundLink]
    stdout: StdioCollector {
      onStreamFinished: root.setBackground(String(text || "").trim(), false)
    }
  }

  Process {
    id: recoverProc
    command: [
      "bash", "-c",
      'target=$(readlink -f "$1"); if [[ -e $target ]]; then echo "$target"; else ' +
      'find "$2" -maxdepth 1 -type f \\( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \\) | sort | head -n 1; fi',
      "resolve", root.currentBackgroundLink, root.currentThemeBackgrounds
    ]
    stdout: StdioCollector {
      onStreamFinished: root.finishRecovery(text)
    }
  }

  Commons.ShellIpc {
    target: "background"

    function refresh(): void {
      root.refreshBackground()
    }

    function set(path: string): void {
      root.setBackground(path, false)
    }

    function setInstant(path: string): void {
      root.setBackground(path, true)
    }

    function setSuspended(value: string): void {
      root.suspended = value === "true"
    }

    function transition(fromPath: string, path: string): void {
      root.transitionBackground(fromPath, path, path, false, false)
    }

    function themeTransition(fromPath: string, path: string, finalPath: string, colorsB64: string, shellB64: string): void {
      root.transitionBackgroundWithTheme(fromPath, path, finalPath, colorsB64, shellB64)
    }

    function prepare(path: string): void {
      root.prepareBackground(path)
    }

    function openStudio(): void {
      root.openStudio()
    }

    function previewLock(): void {
      root.previewLockScreen()
    }

    function previewLuks(): void {
      root.previewLuksPage()
    }

    function setSyncTogether(value: string): void {
      root.setSyncTogether(value === "true" || value === "1")
    }
  }

  Timer {
    id: preparedBackgroundTimer
    interval: 5000
    repeat: false
    onTriggered: root.preparedBackground = ""
  }

  Timer {
    id: revealGraceTimer
    interval: 250
    repeat: false
    onTriggered: root.beginReveal()
  }

  Timer {
    id: pendingThemeFallbackTimer
    interval: 300
    repeat: false
    onTriggered: root.applyPendingTheme()
  }

  NumberAnimation {
    id: revealAnimation
    target: root
    property: "revealProgress"
    from: 0
    to: 1
    duration: Commons.Style.duration(840)
    easing.type: Easing.OutCubic
    onFinished: {
      if (root.incomingBackground) {
        root.displayedBackground = root.currentBackground && !root.isVideo(root.currentBackground)
          ? root.currentBackground : root.incomingBackground
        root.finishingTransition = true
      }
      root.revealProgress = 1
      Qt.callLater(root.maybeFinishTransition)
    }
  }

  Component.onCompleted: {
    refreshBackground()
    refreshPluginStates()
  }

  Variants {
    id: backgrounds
    model: Quickshell.screens

    PanelWindow {
      id: panel
      required property var modelData

      screen: modelData
      visible: !root.suspended
      anchors { top: true; bottom: true; left: true; right: true }

      color: "transparent"
      updatesEnabled: true

      property bool maskReady: false
      function incomingReady() {
        return root.incomingBackground !== "" && incomingFrame.status === Image.Ready
      }
      property int readyFrames: 0

      readonly property bool pixelFieldActive: root.isPixelField(root.displayedBackground)
      readonly property bool pixelFieldClean: root.isCleanPixelField(root.displayedBackground)
      readonly property var hyprMonitor: screen ? Hyprland.monitorFor(screen) : null
      readonly property var activeWorkspace: hyprMonitor ? hyprMonitor.activeWorkspace : null
      readonly property bool underFullscreen: !!(activeWorkspace && activeWorkspace.hasFullscreen)
      readonly property bool dpmsOff: !!(hyprMonitor && hyprMonitor.lastIpcObject && hyprMonitor.lastIpcObject.dpmsStatus === false)
      readonly property bool pixelFieldPaused: root.suspended || root.sessionLocked || root.displaysBlanked || underFullscreen || dpmsOff

      readonly property bool pixelFieldReady: pixelFieldLoader.item ? pixelFieldLoader.item.hasPaintedOnce : false
      readonly property bool backgroundReady: pixelFieldActive
        ? (pixelFieldReady || readyFrames >= 2)
        : (base.ready && readyFrames >= 2)
      readonly property bool backgroundFailed: !pixelFieldActive && base.failed

      FrameAnimation {
        running: (base.ready || panel.pixelFieldActive) && panel.readyFrames < 2
        onTriggered: panel.readyFrames += 1
      }

      readonly property bool sized: width > 0 && height > 0
      readonly property int decodeWidth: sized ? Math.ceil(width * screen.devicePixelRatio) : 0
      readonly property int decodeHeight: sized ? Math.ceil(height * screen.devicePixelRatio) : 0

      function decodeSize(path) {
        if (!sized || !path) return Qt.size(0, 0)
        var native = root.nativeSizes[path]
        if (native === undefined) return Qt.size(0, 0)
        if (native.width > 0 && (native.width < decodeWidth || native.height < decodeHeight)) return Qt.size(native.width, native.height)
        return Qt.size(decodeWidth, decodeHeight)
      }

      function maybeStartReveal() {
        if (!incomingReady() || root.revealProgress >= 1 || maskReady) return
        Qt.callLater(function() {
          if (!incomingReady() || root.revealProgress >= 1 || maskReady) return
          root.startReveal(panel)
        })
      }

      WlrLayershell.namespace: "omarchy-background"
      WlrLayershell.layer: WlrLayer.Background
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
      exclusionMode: ExclusionMode.Ignore

      // Release decoded still texture (~8 MB) whenever live PixelField is active.
      Ui.BackgroundMedia {
        id: base
        anchors.fill: parent
        path: panel.pixelFieldActive ? "" : root.displayedBackground
        version: root.reloadVersion
        cached: true
        constrainDecode: true
        decodeSize: panel.decodeSize(root.displayedBackground)
        onFailedChanged: if (failed) root.recoverBackground(path)
        onReadyChanged: panel.readyFrames = 0
      }

      // Live OMX-LockScreen-LFS PixelField (~123 KB VRAM, 0% CPU when paused).
      Loader {
        id: pixelFieldLoader
        anchors.fill: parent
        active: panel.pixelFieldActive
        sourceComponent: Component {
          DesktopPixelField {
            anchors.fill: parent
            active: !panel.pixelFieldPaused
            showWordmark: !panel.pixelFieldClean
            wordmarkText: root.activeWordmarkText
            overridePaletteSpec: root.activeOverridePaletteSpec
            overrideEtchMode: root.activeEtchMode
          }
        }
      }

      Image {
        id: oldFrame
        anchors.fill: parent
        readonly property size decode: panel.decodeSize(root.oldBackground)
        source: decode.width > 0 ? root.imageUrl(root.oldBackground) : ""
        sourceSize.width: decode.width
        sourceSize.height: decode.height
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: false
        smooth: true
        mipmap: true
        visible: root.oldBackground !== "" && root.revealProgress < 1
        onStatusChanged: panel.maybeStartReveal()
      }

      Item {
        id: incomingLayer
        anchors.fill: parent
        visible: root.incomingBackground !== "" && incomingFrame.status === Image.Ready && (root.revealProgress >= 1 || panel.maskReady)
        layer.enabled: root.incomingBackground !== "" && panel.maskReady
        layer.smooth: true
        layer.effect: MultiEffect {
          maskEnabled: true
          maskSource: revealMask
          maskThresholdMin: 0.5
          maskSpreadAtMin: 0.02
        }

        Image {
          id: incomingFrame
          anchors.fill: parent
          readonly property string framePath: root.incomingBackground || root.preparedBackground
          readonly property size decode: panel.decodeSize(framePath)
          source: decode.width > 0 ? root.imageUrl(framePath) : ""
          sourceSize.width: decode.width
          sourceSize.height: decode.height
          fillMode: Image.PreserveAspectCrop
          asynchronous: true
          cache: false
          smooth: true
          mipmap: true
          onStatusChanged: panel.maybeStartReveal()
        }
      }

      Item {
        id: revealMask
        anchors.fill: parent
        visible: false
        layer.enabled: root.incomingBackground !== ""

        readonly property real slant: -0.18
        readonly property real centerTop: width / 2 - slant * height / 2
        readonly property real centerBottom: width / 2 + slant * height / 2
        readonly property real reach: width / 2 + Math.abs(slant) * height / 2 + 4
        readonly property real spread: reach * root.revealProgress

        Shape {
          anchors.fill: parent
          antialiasing: true
          preferredRendererType: Shape.CurveRenderer
          ShapePath {
            fillColor: "white"
            strokeColor: "transparent"
            startX: revealMask.centerTop - revealMask.spread; startY: 0
            PathLine { x: revealMask.centerTop + revealMask.spread; y: 0 }
            PathLine { x: revealMask.centerBottom + revealMask.spread; y: revealMask.height }
            PathLine { x: revealMask.centerBottom - revealMask.spread; y: revealMask.height }
            PathLine { x: revealMask.centerTop - revealMask.spread; y: 0 }
          }
        }
      }

      Connections {
        target: root
        function onIncomingBackgroundChanged() {
          panel.maskReady = false
          panel.maybeStartReveal()
        }
      }

      DesktopClicks {
        service: root
        pixelField: pixelFieldLoader.item
      }
    }
  }

  Variants {
    model: Quickshell.screens

    PanelWindow {
      required property var modelData

      screen: modelData
      visible: root.suspended
      color: "transparent"
      anchors { top: true; bottom: true; left: true; right: true }
      exclusionMode: ExclusionMode.Ignore
      WlrLayershell.namespace: "omarchy-background"
      WlrLayershell.layer: WlrLayer.Bottom
      WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

      DesktopClicks { service: root }
    }
  }

  component DesktopClicks: MouseArea {
    required property var service
    property var pixelField: null
    anchors.fill: parent
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    onPressed: function(mouse) {
      if (pixelField && mouse.button === Qt.LeftButton) pixelField.pointerPressed(mouse.x, mouse.y)
    }
    onReleased: function(mouse) {
      if (pixelField && mouse.button === Qt.LeftButton) pixelField.pointerReleased(mouse.x, mouse.y)
      else if (mouse.button === Qt.MiddleButton) service.openStudio()
    }
    onDoubleClicked: function(mouse) {
      if (mouse.button === Qt.RightButton) service.openThemeSwitcher()
      else if (mouse.button === Qt.LeftButton) service.openSelector()
      mouse.accepted = true
    }
  }
}
