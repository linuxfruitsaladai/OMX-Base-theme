import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons as Commons
import "PixelFieldModel.js" as Model

// Ultra-low-RAM & low-CPU desktop PixelField ported from OMX-LockScreen-LFS.
// - 1px-per-cell background Canvas (~68 KB VRAM) using horizontal run-length fillRect
// - 3x-cell wordmark Canvas (~55 KB VRAM) repainted only during etch/shimmer/ripple
// - Supports 5-240 color sets across 12 perceptual OKLab/OKLCH harmonies and live custom pixel wordmark text
Item {
  id: root

  property bool active: true
  property bool showWordmark: true
  property string wordmarkText: "OMARCHY"
  property real minCellSize: 4
  property var overridePaletteSpec: null
  property string overrideEtchMode: ""

  readonly property string normalizedWordmarkText: Model.safeWordmarkText(wordmarkText)

  readonly property var valueNoise: Model.buildValueNoise(Model.VALUE_SEED)
  readonly property var hashNoise: Model.buildHashNoise(Model.HASH_SEED)
  readonly property var sinLut: Model.buildSinLut()
  readonly property var rippleBitmap: Model.buildRippleBitmap()

  property var wordmarkData: Model.buildWordmarkData(normalizedWordmarkText, hashNoise)
  readonly property int wmCols: wordmarkData ? wordmarkData.width : Model.WORDMARK_WIDTH
  readonly property int wmRows: wordmarkData ? wordmarkData.height : Model.WORDMARK_HEIGHT
  readonly property var wordmarkMask: wordmarkData ? wordmarkData.mask : Model.buildWordmarkMask()
  readonly property var wordmarkPixels: wordmarkData ? wordmarkData.pixels : Model.buildWordmarkPixels(hashNoise)

  readonly property real computedWordmarkWidth: Math.max(
    1,
    Math.min(Model.WORDMARK_WIDTH_RATIO * (width - Model.WORDMARK_WIDTH_MARGIN), Model.WORDMARK_MAX_WIDTH)
  )
  readonly property real computedCellSize: Math.max(
    minCellSize,
    Math.min(18, computedWordmarkWidth / Math.max(1, wmCols))
  )
  readonly property real computedWordmarkActualWidth: computedCellSize * wmCols
  readonly property real computedWordmarkHeight: computedCellSize * wmRows

  readonly property string stateHome: Quickshell.env("HOME") + "/.local/state"
  property string themeName: ""
  property var palette: Model.resolvePalette(
    themeName,
    Commons.Color.background,
    Commons.Color.accent,
    Commons.Color.foreground,
    Commons.Color.urgent,
    overridePaletteSpec
  )

  property real cellSize: 10
  property real wordmarkX: 0
  property real wordmarkY: 0
  property real wordmarkW: 896
  property real wordmarkH: 210
  property int startCol: 0
  property int startRow: 0
  property int gridCols: 1
  property int gridRows: 1

  property var cellFade: null
  property var cellThreshold: null
  property var cellHashVal: null
  property var cellSparklePhase: null
  property var cellWmMask: null
  property var cellIntroDelay: null
  property var cellCx: null
  property var cellCy: null
  property var cellU1: null
  property var cellU2: null
  property var cellV1: null
  property var cellV2: null
  property var vigIdx: null
  property var vigRow: null
  property var vigCol: null
  property var gridOut: null

  property var colC10: null
  property var colC20: null
  property var rowR10: null
  property var rowR20: null

  property real orbX: -10000
  property real orbY: -10000
  property real orbStrength: 0
  property var orbCharging: null
  property double orbNextSpawnMs: Infinity

  property real orb2X: -10000
  property real orb2Y: -10000
  property real orb2Strength: 0

  property var activeHoldRipple: null
  property var ripples: []

  property int etchModeIndex: 0
  property string etchMode: "laseretch"
  property double etchStartMs: 0
  property double lastAutoEtchMs: 0

  readonly property var lightX: new Float32Array(2)
  readonly property var lightY: new Float32Array(2)
  readonly property var lightStrength: new Float32Array(2)
  readonly property var lightReach: new Float32Array(2)
  readonly property var lightReachSq: new Float32Array(2)

  readonly property var rplX: new Float32Array(8)
  readonly property var rplY: new Float32Array(8)
  readonly property var rplCellPx: new Float32Array(8)
  readonly property var rplAmp: new Float32Array(8)
  readonly property var rplError: new Uint8Array(8)

  property double startTimeMs: Date.now()
  property double renderElapsedMs: 0
  property bool hasPaintedOnce: false
  property bool hasPaintedWordmarkOnce: false
  property bool wordmarkNeedsClearPaint: false

  property int frameLightCount: 0
  property int frameRippleCount: 0
  property double frameTSec: 0
  property real frameIntroNorm: 1
  property bool frameReduce: false
  property bool frameBusy: false

  clip: true

  Rectangle {
    anchors.fill: parent
    color: root.palette.bgCss
  }

  FileView {
    path: root.stateHome + "/omarchy/current/theme.name"
    watchChanges: true
    printErrors: false
    onLoaded: root.themeName = String(text() || "").trim()
    onFileChanged: reload()
    onLoadFailed: root.themeName = ""
  }

  function triggerEtch(forcedMode) {
    var modes = Model.ETCH_MODES
    if (forcedMode && modes.indexOf(forcedMode) !== -1) {
      etchModeIndex = modes.indexOf(forcedMode)
      etchMode = forcedMode
    } else {
      etchModeIndex = (etchModeIndex + 1) % modes.length
      etchMode = modes[etchModeIndex]
    }
    var now = Date.now()
    etchStartMs = now
    lastAutoEtchMs = now
    frameBusy = true
  }

  function hitTestWordmark(px, py) {
    return showWordmark
      && px >= wordmarkX && px < wordmarkX + wordmarkW
      && py >= wordmarkY && py < wordmarkY + wordmarkH
  }

  function requestRender(elapsedMs, nowMs) {
    var now = nowMs || Date.now()
    renderElapsedMs = elapsedMs
    if (fieldCanvas.available && root.cellFade && root.gridCols > 0 && root.gridRows > 0) {
      fieldCanvas.requestPaint()
    }
    if (root.showWordmark && wordmarkCanvas.available && root.wordmarkW > 1 && root.wordmarkH > 1) {
      var etching = (now - root.etchStartMs) < ((Model.ETCH_DURATION_SEC + Model.ETCH_SETTLE_SEC) * 1000 + 80)
      var shimmerPhase = ((elapsedMs / 1000) % Model.SHIMMER_PERIOD_SEC) / Model.SHIMMER_PERIOD_SEC
      var inShimmer = shimmerPhase < 0.25
      if (etching || inShimmer || root.ripples.length > 0 || !root.hasPaintedWordmarkOnce || root.wordmarkNeedsClearPaint) {
        root.wordmarkNeedsClearPaint = etching || inShimmer || root.ripples.length > 0
        wordmarkCanvas.requestPaint()
      }
    }
  }

  function refreshPalette() {
    root.palette = Model.resolvePalette(
      themeName,
      Commons.Color.background,
      Commons.Color.accent,
      Commons.Color.foreground,
      Commons.Color.urgent,
      root.overridePaletteSpec
    )
    root.hasPaintedWordmarkOnce = false
    if (root.cellFade) requestRender(Commons.Style.reduceMotion ? 0 : (Date.now() - startTimeMs))
  }

  onThemeNameChanged: refreshPalette()
  onOverridePaletteSpecChanged: refreshPalette()
  onOverrideEtchModeChanged: {
    if (overrideEtchMode && Model.ETCH_MODES.indexOf(overrideEtchMode) !== -1) {
      triggerEtch(overrideEtchMode)
    }
  }
  onNormalizedWordmarkTextChanged: {
    wordmarkData = Model.buildWordmarkData(normalizedWordmarkText, hashNoise)
    rebuildGrid()
    if (showWordmark && wordmarkCanvas.available) {
      hasPaintedWordmarkOnce = false
      wordmarkCanvas.requestPaint()
    }
  }

  Connections {
    target: Commons.Color
    function onBackgroundChanged() { root.refreshPalette() }
    function onAccentChanged() { root.refreshPalette() }
    function onForegroundChanged() { root.refreshPalette() }
    function onUrgentChanged() { root.refreshPalette() }
  }

  function rebuildGrid() {
    if (width < 2 || height < 2) return

    var L = root.computedCellSize
    if (!isFinite(L) || L <= 0) return
    var wmColsNow = Math.max(1, root.wmCols || Model.WORDMARK_WIDTH)
    var wmRowsNow = Math.max(1, root.wmRows || Model.WORDMARK_HEIGHT)
    var wmWidth = L * wmColsNow
    var wmHeight = L * wmRowsNow
    var fx = (width - wmWidth) / 2
    var fy = (height - wmHeight) / 2

    var z = -Math.ceil(fx / L) - 1
    var b = -Math.ceil(fy / L) - 1
    var cols = Math.max(1, Math.ceil((width - fx) / L) - z + 1)
    var rows = Math.max(1, Math.ceil((height - fy) / L) - b + 1)
    var total = cols * rows
    if (!isFinite(total) || total < 1 || total > 2000000) return

    root.cellSize = L
    root.wordmarkX = fx
    root.wordmarkY = fy
    root.wordmarkW = wmWidth
    root.wordmarkH = wmHeight
    root.startCol = z
    root.startRow = b
    root.gridCols = cols
    root.gridRows = rows

    var fade = new Float32Array(total)
    var thresh = new Float32Array(total)
    var hashVals = new Float32Array(total)
    var sparklePhase = new Uint8Array(total)
    var wmCellMask = new Uint8Array(total)
    var introDelay = new Float32Array(total)
    var cxArr = new Float32Array(cols)
    var cyArr = new Float32Array(rows)
    var u1Arr = new Float32Array(cols)
    var u2Arr = new Float32Array(cols)
    var v1Arr = new Float32Array(rows)
    var v2Arr = new Float32Array(rows)

    var invScale = 1 / Model.NOISE_SCALE
    for (var ci = 0; ci < cols; ci++) {
      var gc = z + ci
      cxArr[ci] = fx + (gc + 0.5) * L
      u1Arr[ci] = gc * invScale + 1024
      u2Arr[ci] = gc * invScale * 0.55 + 1024
    }
    for (var ri = 0; ri < rows; ri++) {
      var gr = b + ri
      cyArr[ri] = fy + (gr + 0.5) * L
      v1Arr[ri] = gr * invScale + 1024
      v2Arr[ri] = gr * invScale * 0.55 + 1024
    }

    var bayer = Model.BAYER_8X8
    var hNoise = root.hashNoise
    var wmMask = root.wordmarkMask
    var showWm = root.showWordmark
    var halfW = width * 0.5
    var halfH = height * 0.5
    var maxDiag = Math.sqrt(halfW * halfW + halfH * halfH) || 1
    var vIdxList = []
    var vRowList = []
    var vColList = []

    for (var rowIdx = 0; rowIdx < rows; rowIdx++) {
      var gridR = b + rowIdx
      var cy = cyArr[rowIdx]
      var ny = (cy / height) * 2 - 1
      var bayerRow = (gridR & 7) << 3
      var hashRow = (gridR & 63) << 6
      var isWmRow = showWm && gridR >= 0 && gridR < wmRowsNow

      for (var colIdx = 0; colIdx < cols; colIdx++) {
        var gridC = z + colIdx
        var idx = rowIdx * cols + colIdx
        var cx = cxArr[colIdx]
        var nx = (cx / width) * 2 - 1

        var radial = Math.sqrt(nx * nx + ny * ny * 0.82)
        var vig = Math.min(1, Math.max(0, (radial - 0.42) / 0.85))
        var cf = vig * vig * 0.62
        fade[idx] = cf

        var hIdx = hashRow + (gridC & 63)
        var hv = hNoise[hIdx]
        hashVals[idx] = hv
        thresh[idx] = 0.78 * ((bayer[bayerRow + (gridC & 7)] + 0.5) / 64) + 0.22 * hv
        sparklePhase[idx] = Math.floor(hNoise[(gridR * 37 + gridC * 11) & 4095] * Model.SIN_LUT_SIZE) & (Model.SIN_LUT_SIZE - 1)

        if (isWmRow && gridC >= 0 && gridC < wmColsNow && wmMask[gridR * wmColsNow + gridC] === 1) {
          wmCellMask[idx] = 1
          introDelay[idx] = 0
        } else {
          wmCellMask[idx] = 0
          var cdx = cx - halfW
          var cdy = cy - halfH
          var distNorm = Math.sqrt(cdx * cdx + cdy * cdy) / maxDiag
          introDelay[idx] = distNorm * 0.6 + hv * 0.35
          if (cf > 0.0012) {
            vIdxList.push(idx)
            vRowList.push(rowIdx)
            vColList.push(colIdx)
          }
        }
      }
    }

    var vLen = vIdxList.length
    var vIdxArr = new Uint32Array(vLen)
    var vRowArr = new Uint16Array(vLen)
    var vColArr = new Uint16Array(vLen)
    for (var vi = 0; vi < vLen; vi++) {
      vIdxArr[vi] = vIdxList[vi]
      vRowArr[vi] = vRowList[vi]
      vColArr[vi] = vColList[vi]
    }

    root.cellFade = fade
    root.cellThreshold = thresh
    root.cellHashVal = hashVals
    root.cellSparklePhase = sparklePhase
    root.cellWmMask = wmCellMask
    root.cellIntroDelay = introDelay
    root.vigIdx = vIdxArr
    root.vigRow = vRowArr
    root.vigCol = vColArr
    root.cellCx = cxArr
    root.cellCy = cyArr
    root.cellU1 = u1Arr
    root.cellU2 = u2Arr
    root.cellV1 = v1Arr
    root.cellV2 = v2Arr
    root.gridOut = new Uint8Array(total)

    root.colC10 = new Uint16Array(cols)
    root.colC20 = new Uint16Array(cols)
    root.rowR10 = new Uint16Array(rows)
    root.rowR20 = new Uint16Array(rows)

    root.hasPaintedWordmarkOnce = false

    if (root.active || !root.hasPaintedOnce) {
      requestRender(Commons.Style.reduceMotion ? 0 : (Date.now() - startTimeMs))
    }
  }

  onWidthChanged: rebuildGrid()
  onHeightChanged: rebuildGrid()
  onShowWordmarkChanged: {
    rebuildGrid()
    if (showWordmark && wordmarkCanvas.available) wordmarkCanvas.requestPaint()
  }
  onActiveChanged: {
    if (active) {
      var now = Date.now()
      if (!hasPaintedOnce) {
        startTimeMs = now
        etchStartMs = now
        lastAutoEtchMs = now
        etchMode = Model.ETCH_MODES[etchModeIndex]
      }
      if (!cellFade) rebuildGrid()
      else requestRender(Commons.Style.reduceMotion ? 0 : (now - startTimeMs), now)
    }
  }

  function pointerPressed(px, py) {
    if (hitTestWordmark(px, py)) {
      if (!Commons.Style.reduceMotion) triggerEtch()
      return
    }
    if (Commons.Style.reduceMotion) return
    activeHoldRipple = { x: px, y: py, startMs: Date.now() }
    frameBusy = true
  }

  function pointerReleased(px, py) {
    if (!activeHoldRipple) return
    var nowMs = Date.now()
    var charge = Math.min((nowMs - activeHoldRipple.startMs) / 1000 / Model.RIPPLE_CHARGE_DURATION, 1)
    spawnRipple(activeHoldRipple.x, activeHoldRipple.y, charge, nowMs, false)
    activeHoldRipple = null
  }

  function spawnRipple(x, y, charge, nowMs, isError) {
    var fromSize = Model.RIPPLE_FROM_BASE + Model.RIPPLE_FROM_CHARGE * charge
    var next = ripples.slice(-5)
    next.push({
      x: x,
      y: y,
      bornMs: nowMs,
      from: fromSize,
      to: (fromSize + (isError ? 3.5 : 1.0) + 3.2 * charge) * (0.92 + Math.random() * 0.16),
      life: (isError ? 0.85 : (0.55 + 0.55 * charge)) * (0.92 + Math.random() * 0.16),
      err: !!isError
    })
    ripples = next
    frameBusy = true
  }

  function updateSimulation(nowMs) {
    var reduce = Commons.Style.reduceMotion
    var tSec = reduce ? 0 : root.renderElapsedMs / 1000
    var L = root.cellSize

    if (!reduce && root.showWordmark && (nowMs - root.lastAutoEtchMs) >= 18000) {
      root.triggerEtch()
    }

    var orbTarget = 0
    var orb2Target = 0
    if (!reduce) {
      var rx1 = 0.44 * (1 + 0.1 * Math.sin(tSec * 0.11))
      var ry1 = 0.38 * (1 + 0.1 * Math.sin(tSec * 0.09 + 2))
      root.orbX = root.width * (0.5 + rx1 * Math.sin(tSec * 0.65))
      root.orbY = root.height * (0.48 + ry1 * Math.sin(tSec * 0.39 + 1.1))
      orbTarget = Model.ORB_BASE_STRENGTH

      var rx2 = 0.42 * (1 + 0.08 * Math.cos(tSec * 0.13))
      var ry2 = 0.36 * (1 + 0.08 * Math.sin(tSec * 0.07 + 0.6))
      root.orb2X = root.width * (0.5 - rx2 * Math.sin(tSec * 0.47 + 2.4))
      root.orb2Y = root.height * (0.52 - ry2 * Math.cos(tSec * 0.31 + 0.7))
      orb2Target = Model.ORB_SECOND_STRENGTH

      if (root.orbNextSpawnMs === Infinity) {
        root.orbNextSpawnMs = nowMs + Model.randInRange(Model.ORB_WAIT_MIN, Model.ORB_WAIT_MAX) * 1000
      }

      if (root.orbCharging !== null) {
        if (nowMs >= root.orbCharging.fireMs) {
          root.spawnRipple(root.orbCharging.x, root.orbCharging.y, root.orbCharging.charge, nowMs, false)
          root.orbCharging = null
          root.orbNextSpawnMs = nowMs + Model.randInRange(Model.ORB_COOLDOWN_MIN, Model.ORB_COOLDOWN_MAX) * 1000
        }
      } else if (nowMs >= root.orbNextSpawnMs) {
        var chargeAmt = Model.randInRange(Model.ORB_CHARGE_MIN, Model.ORB_CHARGE_MAX)
        var durMs = (Model.RIPPLE_CHARGE_DURATION * (0.4 + 0.6 * chargeAmt)) * 1000
        root.orbCharging = { x: root.orbX, y: root.orbY, charge: chargeAmt, fireMs: nowMs + durMs }
      }
    }
    root.orbStrength += (orbTarget - root.orbStrength) * 0.12
    root.orb2Strength += (orb2Target - root.orb2Strength) * 0.12

    var reachPx = Model.ORB_REACH_CELLS * L
    var lightCount = 0
    if (root.orbStrength > 0.01) {
      root.lightX[lightCount] = root.orbX
      root.lightY[lightCount] = root.orbY
      root.lightStrength[lightCount] = root.orbStrength
      root.lightReach[lightCount] = reachPx
      root.lightReachSq[lightCount] = reachPx * reachPx
      lightCount++
    }
    if (root.orb2Strength > 0.01) {
      root.lightX[lightCount] = root.orb2X
      root.lightY[lightCount] = root.orb2Y
      root.lightStrength[lightCount] = root.orb2Strength
      root.lightReach[lightCount] = reachPx * 0.85
      root.lightReachSq[lightCount] = (reachPx * 0.85) * (reachPx * 0.85)
      lightCount++
    }

    var rCount = 0
    if (!reduce && root.ripples.length > 0) {
      var alive = []
      for (var ri = 0; ri < root.ripples.length; ri++) {
        var rpl = root.ripples[ri]
        var ageSec = (nowMs - rpl.bornMs) / 1000
        if (ageSec >= rpl.life) continue
        alive.push(rpl)
        if (rCount >= 8) continue
        var p = ageSec / rpl.life
        var invP = 1 - p
        var sizeCells = rpl.from + (rpl.to - rpl.from) * (1 - invP * invP * invP)
        var fadeAmp = invP * invP
        var amp = fadeAmp * (rpl.err ? 1.15 : Model.ORB_RIPPLE_STRENGTH)
        root.rplX[rCount] = rpl.x
        root.rplY[rCount] = rpl.y
        root.rplCellPx[rCount] = sizeCells * L
        root.rplAmp[rCount] = amp
        root.rplError[rCount] = rpl.err ? 1 : 0
        rCount++
      }
      if (alive.length !== root.ripples.length) root.ripples = alive
    }

    var etching = (nowMs - root.etchStartMs) < ((Model.ETCH_DURATION_SEC + Model.ETCH_SETTLE_SEC) * 1000 + 80)
    root.frameBusy = etching || rCount > 0 || root.activeHoldRipple !== null || (nowMs - root.startTimeMs) < 750
    root.frameLightCount = lightCount
    root.frameRippleCount = rCount
    root.frameTSec = tSec
    root.frameIntroNorm = reduce ? 1.0 : Math.min(1.0, tSec / Model.INTRO_DURATION_SEC)
    root.frameReduce = reduce
  }

  // 1px-per-cell background canvas (~68 KB VRAM) using horizontal run-length fillRect
  Canvas {
    id: fieldCanvas
    x: root.wordmarkX + root.startCol * root.cellSize
    y: root.wordmarkY + root.startRow * root.cellSize
    width: Math.max(1, root.gridCols)
    height: Math.max(1, root.gridRows)
    smooth: false
    antialiasing: false
    renderTarget: Canvas.Image
    renderStrategy: Canvas.Immediate

    transform: Scale {
      origin.x: 0
      origin.y: 0
      xScale: root.cellSize
      yScale: root.cellSize
    }

    onAvailableChanged: {
      if (available && root.cellFade && (root.active || !root.hasPaintedOnce)) {
        root.requestRender(Commons.Style.reduceMotion ? 0 : (Date.now() - root.startTimeMs))
      }
    }

    onPaint: {
      if (!root.cellFade || !root.vigIdx || root.gridCols < 1 || root.gridRows < 1) return
      var ctx = getContext("2d")
      if (!ctx) return

      var cols = root.gridCols
      var rows = root.gridRows
      var L = root.cellSize
      var nowMs = Date.now()
      root.updateSimulation(nowMs)

      ctx.clearRect(0, 0, cols, rows)

      var tSec = root.frameTSec
      var introNorm = root.frameIntroNorm
      var cssTable = root.palette.css
      var nStops = root.palette.colorCount || 5
      var errRole = root.palette.errorRole || (nStops + 1)
      var harm = (root.palette.spec && root.palette.spec.harmony) || "classic"
      var multiColor = nStops > 5 || harm === "mixture" || harm === "prism" || harm === "spectrum" || harm === "triadic" || harm === "tetradic" || harm === "analogous" || harm === "complementary" || harm === "split"
      var maxStopIdx = nStops - 1
      var vNoise = root.valueNoise
      var sLut = root.sinLut
      var sLutMask = Model.SIN_LUT_SIZE - 1
      var rBitmap = root.rippleBitmap
      var rSize = Model.RIPPLE_SIZE
      var rHalf = rSize * 0.5

      var lightCount = root.frameLightCount
      var rCount = root.frameRippleCount
      var lx = root.lightX, ly = root.lightY, ls = root.lightStrength
      var lr = root.lightReach, lrs = root.lightReachSq

      var rX = root.rplX, rY = root.rplY, rPx = root.rplCellPx
      var rAmp = root.rplAmp, rErr = root.rplError

      var fade = root.cellFade
      var thresh = root.cellThreshold
      var hVals = root.cellHashVal
      var spPhase = root.cellSparklePhase
      var wmMask = root.cellWmMask
      var introD = root.cellIntroDelay
      var vigIdx = root.vigIdx
      var vigRow = root.vigRow
      var vigCol = root.vigCol
      var vigCount = vigIdx.length
      var out = root.gridOut
      out.fill(0)

      var cxArr = root.cellCx, cyArr = root.cellCy
      var u1Arr = root.cellU1, u2Arr = root.cellU2
      var v1Arr = root.cellV1, v2Arr = root.cellV2

      var offX1 = tSec * 0.14
      var offY1 = -tSec * 0.055 + 128
      var offX2 = -tSec * 0.08 + 128
      var offY2 = tSec * 0.06
      var timePhase = ((tSec * 1.1 / (Math.PI * 2)) * Model.SIN_LUT_SIZE) | 0
      var showIntro = introNorm < 1.0

      var c10 = root.colC10, c20 = root.colC20
      for (var ci = 0; ci < cols; ci++) {
        c10[ci] = Math.round(u1Arr[ci] + offX1) & 127
        c20[ci] = Math.round(u2Arr[ci] + offX2) & 127
      }
      var r10 = root.rowR10, r20 = root.rowR20
      for (var ri = 0; ri < rows; ri++) {
        r10[ri] = (Math.round(v1Arr[ri] + offY1) & 127) << 7
        r20[ri] = (Math.round(v2Arr[ri] + offY2) & 127) << 7
      }

      // Pass 1: sparse outer vignette cells
      for (var vi = 0; vi < vigCount; vi++) {
        var idx = vigIdx[vi]
        if (showIntro && introNorm < introD[idx]) continue
        var rowIdx = vigRow[vi]
        var colIdx = vigCol[vi]
        var nVal = 0.6 * vNoise[r10[rowIdx] + c10[colIdx]] + 0.4 * vNoise[r20[rowIdx] + c20[colIdx]]
        var sparkle = sLut[(timePhase + spPhase[idx]) & sLutMask]
        var h = fade[idx] * (0.3 + 0.52 * nVal * nVal + 0.18 * sparkle)
        if (h > thresh[idx]) {
          if (!multiColor) {
            out[idx] = 1
          } else {
            var vNorm = Math.min(1, Math.max(0, 0.55 * nVal + 0.45 * hVals[idx]))
            out[idx] = 1 + Math.round(vNorm * maxStopIdx)
          }
        }
      }

      // Pass 2: bounding-box light orbs
      var originX = root.wordmarkX + root.startCol * L
      var originY = root.wordmarkY + root.startRow * L
      for (var li = 0; li < lightCount; li++) {
        var ox = lx[li], oy = ly[li], os = ls[li], or = lr[li], ors = lrs[li]
        var minC = Math.max(0, Math.floor((ox - or - originX) / L))
        var maxC = Math.min(cols - 1, Math.ceil((ox + or - originX) / L))
        var minR = Math.max(0, Math.floor((oy - or - originY) / L))
        var maxR = Math.min(rows - 1, Math.ceil((oy + or - originY) / L))
        for (var r = minR; r <= maxR; r++) {
          var dy = cyArr[r] - oy
          var dySq = dy * dy
          var rBase = r * cols
          for (var c = minC; c <= maxC; c++) {
            var pIdx = rBase + c
            if (wmMask[pIdx] === 1 || (showIntro && introNorm < introD[pIdx])) continue
            var dx = cxArr[c] - ox
            var dSq = dx * dx + dySq
            if (dSq >= ors) continue
            var lf = 1 - dSq / ors
            var lstr = lf * lf * os
            if (lstr * 0.6 > thresh[pIdx] || out[pIdx] > 0) {
              var role = !multiColor
                ? (lstr > 0.34 ? 3 : (lstr > 0.1 ? 2 : 1))
                : (1 + Math.round(Math.min(1, 0.2 + lstr * 1.15) * maxStopIdx))
              if (role > out[pIdx]) out[pIdx] = role
            }
          }
        }
      }

      // Pass 3: bounding-box pixel ripples
      for (var rpi = 0; rpi < rCount; rpi++) {
        var rx0 = rX[rpi], ry0 = rY[rpi], rpx = rPx[rpi], ramp = rAmp[rpi], rerr = rErr[rpi] === 1
        var halfPx = rHalf * rpx
        var rMinC = Math.max(0, Math.floor((rx0 - halfPx - originX) / L))
        var rMaxC = Math.min(cols - 1, Math.ceil((rx0 + halfPx - originX) / L))
        var rMinR = Math.max(0, Math.floor((ry0 - halfPx - originY) / L))
        var rMaxR = Math.min(rows - 1, Math.ceil((ry0 + halfPx - originY) / L))
        for (var rr = rMinR; rr <= rMaxR; rr++) {
          var bmY = Math.floor((cyArr[rr] - ry0) / rpx + rHalf)
          if (bmY < 0 || bmY >= rSize) continue
          var bmRow = bmY * rSize
          var rrBase = rr * cols
          for (var cc = rMinC; cc <= rMaxC; cc++) {
            var bmX = Math.floor((cxArr[cc] - rx0) / rpx + rHalf)
            if (bmX < 0 || bmX >= rSize || rBitmap[bmRow + bmX] !== 1) continue
            var qIdx = rrBase + cc
            if (wmMask[qIdx] === 1 || (showIntro && introNorm < introD[qIdx])) continue
            if (ramp * 1.15 > thresh[qIdx] || out[qIdx] > 0) {
              var rRole
              if (rerr && ramp > 0.2) {
                rRole = errRole
              } else if (!multiColor) {
                rRole = ramp > 0.34 ? 3 : (ramp > 0.1 ? 2 : 1)
              } else {
                rRole = 1 + Math.round(Math.min(1, 0.25 + ramp * 1.1) * maxStopIdx)
              }
              if (rRole > out[qIdx]) out[qIdx] = rRole
            }
          }
        }
      }

      // Pass 4: horizontal run-length fillRect emission
      var lastFill = cssTable[0]
      for (var rowOutIdx = 0; rowOutIdx < rows; rowOutIdx++) {
        var rowOff = rowOutIdx * cols
        var colCursor = 0
        while (colCursor < cols) {
          var palId = out[rowOff + colCursor]
          if (palId === 0) {
            colCursor++
            continue
          }
          var runEnd = colCursor + 1
          while (runEnd < cols && out[rowOff + runEnd] === palId) runEnd++
          var css = cssTable[palId] || cssTable[1]
          if (css !== lastFill) {
            ctx.fillStyle = css
            lastFill = css
          }
          ctx.fillRect(colCursor, rowOutIdx, runEnd - colCursor, 1)
          colCursor = runEnd
        }
      }

      root.hasPaintedOnce = true
    }
  }

  // 3x-cell wordmark canvas scaled by GPU
  Canvas {
    id: wordmarkCanvas
    visible: root.showWordmark
    x: root.wordmarkX
    y: root.wordmarkY
    width: root.showWordmark ? Math.max(1, root.wmCols * Model.WORDMARK_SUBCELL) : 1
    height: root.showWordmark ? Math.max(1, root.wmRows * Model.WORDMARK_SUBCELL) : 1
    smooth: false
    antialiasing: false
    renderTarget: Canvas.Image
    renderStrategy: Canvas.Immediate

    transform: Scale {
      origin.x: 0
      origin.y: 0
      xScale: root.cellSize / Model.WORDMARK_SUBCELL
      yScale: root.cellSize / Model.WORDMARK_SUBCELL
    }

    onAvailableChanged: {
      if (available && root.showWordmark && (root.active || !root.hasPaintedWordmarkOnce)) {
        wordmarkCanvas.requestPaint()
      }
    }

    onPaint: {
      if (!root.showWordmark || width < 2 || height < 2) return
      var ctx = getContext("2d")
      if (!ctx) return

      ctx.clearRect(0, 0, width, height)

      var S = Model.WORDMARK_SUBCELL
      var L = root.cellSize
      var pixels = root.wordmarkPixels
      var count = pixels.length
      var cssTable = root.palette.css
      var nStops = root.palette.colorCount || 5
      var errRole = root.palette.errorRole || (nStops + 1)
      var harm = (root.palette.spec && root.palette.spec.harmony) || "classic"
      var multiColor = nStops > 5 || harm === "mixture" || harm === "prism" || harm === "spectrum" || harm === "triadic" || harm === "tetradic" || harm === "analogous" || harm === "complementary" || harm === "split"
      var maxStopIdx = nStops - 1
      var sLut = root.sinLut
      var sLutMask = Model.SIN_LUT_SIZE - 1

      var nowMs = Date.now()
      var reduce = root.frameReduce || Commons.Style.reduceMotion
      var tSec = reduce ? 0 : root.frameTSec

      var etchElapsed = reduce ? 10 : Math.max(0, (nowMs - root.etchStartMs) / 1000)
      var etchProg = Math.min(1, etchElapsed / Model.ETCH_DURATION_SEC)
      var settleProg = etchElapsed > Model.ETCH_DURATION_SEC
        ? Math.min(1, (etchElapsed - Model.ETCH_DURATION_SEC) / Model.ETCH_SETTLE_SEC)
        : 0
      var etching = !reduce && settleProg < 1

      var mode = root.etchMode
      var wmW = Math.max(1, root.wmCols)
      var wmH = Math.max(1, root.wmRows)
      var fx = root.wordmarkX
      var fy = root.wordmarkY

      var lightCount = root.frameLightCount
      var rCount = root.frameRippleCount
      var lx = root.lightX
      var ly = root.lightY
      var ls = root.lightStrength
      var lr = root.lightReach
      var lrs = root.lightReachSq

      var rX = root.rplX
      var rY = root.rplY
      var rPx = root.rplCellPx
      var rAmp = root.rplAmp
      var rErr = root.rplError
      var rBitmap = root.rippleBitmap
      var rSize = Model.RIPPLE_SIZE
      var rHalf = rSize * 0.5

      var shimmerPhase = (tSec % Model.SHIMMER_PERIOD_SEC) / Model.SHIMMER_PERIOD_SEC
      var shimmerActive = !reduce && !etching && shimmerPhase < 0.24
      var shimmerPos = shimmerActive ? (shimmerPhase / 0.24) * 1.4 - 0.2 : -10

      var lastFill = ""

      for (var i = 0; i < count; i++) {
        var pt = pixels[i]
        var col = pt.col
        var row = pt.row
        var x0 = col * S
        var y0 = row * S
        var cx = fx + (col + 0.5) * L
        var cy = fy + (row + 0.5) * L

        var boost = 0
        var errHit = false
        if (rCount > 0) {
          for (var rpi = 0; rpi < rCount; rpi++) {
            var rx = Math.floor((cx - rX[rpi]) / rPx[rpi] + rHalf)
            var ry = Math.floor((cy - rY[rpi]) / rPx[rpi] + rHalf)
            if (rx >= 0 && ry >= 0 && rx < rSize && ry < rSize) {
              if (rBitmap[ry * rSize + rx] === 1 && rAmp[rpi] > boost) {
                boost = rAmp[rpi]
                errHit = rErr[rpi] === 1
              }
            }
          }
        }
        for (var li = 0; li < lightCount; li++) {
          var ldx = cx - lx[li]
          var ldy = cy - ly[li]
          var dSq = ldx * ldx + ldy * ldy
          if (dSq < lrs[li]) {
            var lf = 1 - dSq / lrs[li]
            var lstr = lf * lf * ls[li]
            if (lstr > boost) boost = lstr
          }
        }

        if (shimmerActive) {
          var diag = (col / wmW) * 0.78 + (row / wmH) * 0.22
          var dShim = Math.abs(diag - shimmerPos)
          if (dShim < 0.14) {
            var sVal = (1 - dShim / 0.14) * 0.52
            if (sVal > boost) boost = sVal
          }
        }

        if (!reduce && !etching && boost < 0.12) {
          var twIdx = (Math.floor(tSec * 22 + pt.hash * 256)) & sLutMask
          if (sLut[twIdx] > 0.965) boost = 0.16
        }

        var finalRole
        if (errHit && boost > 0.22) {
          finalRole = errRole
        } else if (!multiColor) {
          finalRole = boost > 0.45 ? 5 : (boost > 0.12 ? 4 : pt.role)
        } else {
          var baseU = Math.min(1, Math.max(0, pt.colNorm * 0.62 + pt.rowNorm * 0.38))
          var boostedU = (harm === "mixture" || harm === "prism" || harm === "spectrum")
            ? ((baseU + boost * 0.32) % 1.0)
            : Math.min(1, baseU + boost * 0.45)
          finalRole = 1 + Math.round(boostedU * maxStopIdx)
        }

        if (!etching) {
          var baseCss = cssTable[finalRole] || cssTable[1]
          if (baseCss !== lastFill) {
            ctx.fillStyle = baseCss
            lastFill = baseCss
          }
          ctx.fillRect(x0, y0, S, S)
          continue
        }

        var cellTrigger = 0
        if (mode === "laseretch") {
          cellTrigger = (col / wmW) * 0.72 + (row / wmH) * 0.14 + pt.hash * 0.08
        } else if (mode === "beams") {
          var wave = 0.5 + 0.5 * Math.sin((row / wmH) * Math.PI * 2)
          cellTrigger = (col / wmW) * 0.55 + wave * 0.25 + pt.hash * 0.12
        } else if (mode === "decrypt") {
          cellTrigger = pt.hash * 0.65 + (col / wmW) * 0.2
        } else if (mode === "middleout") {
          cellTrigger = Math.abs(col / wmW - 0.5) * 1.45 + pt.hash * 0.18
        } else {
          cellTrigger = ((col / wmW) * 0.6 + (row / wmH) * 0.4) * 0.85 + pt.hash * 0.08
        }

        var localT = (etchProg - cellTrigger * 0.78) / 0.28
        if (localT <= 0) {
          if (mode === "decrypt" && etchProg > 0.05) {
            var dCss = cssTable[1]
            if (dCss !== lastFill) { ctx.fillStyle = dCss; lastFill = dCss }
            ctx.fillRect(x0 + 1, y0 + 1, 1, 1)
          }
          continue
        }

        if (localT >= 1.0 && settleProg >= 0) {
          var sRole = (localT < 1.35 && settleProg < 0.7) ? nStops : finalRole
          var sCss = cssTable[sRole] || cssTable[1]
          if (sCss !== lastFill) { ctx.fillStyle = sCss; lastFill = sCss }
          ctx.fillRect(x0, y0, S, S)
          continue
        }

        var headPhase = Math.max(0, Math.min(1, localT))
        var headU = headPhase > 0.65 ? 1.0 : (headPhase > 0.3 ? 0.75 : 0.5)
        var headRole = !multiColor
          ? (headPhase > 0.65 ? 5 : (headPhase > 0.3 ? 4 : 3))
          : (1 + Math.round(headU * maxStopIdx))
        var hCss = cssTable[headRole] || cssTable[1]
        if (hCss !== lastFill) { ctx.fillStyle = hCss; lastFill = hCss }

        var glyphPick = Math.floor((pt.hash * 17 + etchProg * 23) * 10) % 5
        if (glyphPick === 0) {
          ctx.fillRect(x0, y0 + 1, S, 1)
        } else if (glyphPick === 1) {
          ctx.fillRect(x0 + 1, y0, 1, S)
        } else if (glyphPick === 2) {
          ctx.fillRect(x0, y0, S, 2)
        } else {
          var wSide = headPhase > 0.5 ? 2 : 1
          ctx.fillRect(x0 + (wSide === 1 ? 1 : 0), y0 + (wSide === 1 ? 1 : 0), wSide, wSide)
        }
      }

      root.hasPaintedWordmarkOnce = true
    }
  }

  Timer {
    id: animTimer
    interval: root.frameBusy ? Model.FRAME_INTERVAL_ACTIVE_MS : Model.FRAME_INTERVAL_IDLE_MS
    repeat: true
    running: root.active && !Commons.Style.reduceMotion
    onTriggered: {
      var now = Date.now()
      root.requestRender(now - root.startTimeMs, now)
    }
  }
}
