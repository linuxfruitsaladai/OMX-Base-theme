<p align="center">
  <img src="assets/omx-base-banner.png" alt="OMX-Base-theme pixel-art banner" width="100%" />
</p>

<h1 align="center">🥗🎨 OMX-Base-theme</h1>

<p align="center">
  <b>True-black OLED Omarchy theme + vivid TokyoLED palette + ultra-low-RAM animated PixelField desktop wallpaper.</b><br />
  <sub>A dual-format Omarchy theme (<code>omx-base</code>) and background plugin (<code>linuxfruitsaladai.omx-base-bg</code>) powered by <a href="https://github.com/linuxfruitsaladai/OMX-LockScreen-LFS">OMX-LockScreen-LFS</a>'s Bayer-dithered pixel field, freshly tossed by <b>LinuxFruitSalad-HAZK</b>.</sub>
</p>

---

### 🧪 What's Inside

```toml
[recipe]
palette   = "True-black OLED (#000000) + vivid TokyoLED neon accents (#7aa2f7, #0db9d7, #bb9af7)"
wallpaper = "Live OMX-LockScreen-LFS HeroPixelField + etched OMARCHY wordmark (plus clean mode)"
diet      = "0 video daemons, ~123 KB Canvas VRAM, 0.4%–0.6% CPU idle, 0% CPU when fullscreen/locked"
icons     = "Supports stock Original app icons (no theme overlay) or any Omarchy icon set"
compat    = "Omarchy 4.5 / 4.6+ dual root layout: works as Theme, Shell Plugin, or ./install.sh"
```

---

## Showcase

### 1. Vivid TokyoLED OLED Desktop & Theme Preview
Pure `#000000` OLED surfaces paired with high-contrast `#b8c2e8` / `#dce4ff` text (`>11:1` contrast) and saturated TokyoLED syntax, border, and bar accents inspired by [`omarchy-tokyoled-theme`](https://github.com/Justin-De-Sio/omarchy-tokyoled-theme).

![OMX-Base-theme desktop preview](preview.png)

### 2. Live Animated PixelField & Interactive Effects
<table>
  <tr>
    <td align="center" width="33%">
      <img src="assets/demo-pixelfield-desktop.gif" alt="Bayer reveal, laseretch OMARCHY wordmark, and ambient orb drift" width="100%" />
      <br />
      <sub><b>1. Reveal, Laseretch &amp; Ambient Orbs</b></sub>
    </td>
    <td align="center" width="33%">
      <img src="assets/demo-interactive-ripples.gif" alt="15x15 pixel ring ripples and etch mode cycling" width="100%" />
      <br />
      <sub><b>2. Click Ripples &amp; Etch Modes</b></sub>
    </td>
    <td align="center" width="33%">
      <img src="assets/demo-palette-modes.gif" alt="Wordmark vs clean mode and live theme palette sync" width="100%" />
      <br />
      <sub><b>3. Wordmark / Clean &amp; Live Palette Sync</b></sub>
    </td>
  </tr>
</table>

---

## How It Works

### 1. Pixel Field Engine (`PixelFieldModel.js` & `DesktopPixelField.qml`)
Ported directly from [OMX-LockScreen-LFS](https://github.com/linuxfruitsaladai/OMX-LockScreen-LFS) and `omarchy.org`'s `HeroPixelField` + `wordmark-bitmap`:
- **Noise & Bayer Dithering**: Generates a wraparound `128×128` smoothed value-noise grid (`VALUE_SEED = 10407530`, 2 passes of `3×3` box blur) and a `4096`-entry hash noise array (`HASH_SEED = 663316`), sampling two counter-drifting octaves modulated by a radial vignette and quantized against `0.78 * bayer8x8 + 0.22 * hashNoise`.
- **Dual Orbs & `15×15` Pixel Ripples**: Two out-of-phase Lissajous ambient orbs (`H1`, `H2`) illuminate nearby background cells and wordmark pixels, and periodically (or on desktop click-and-release) spawn expanding `15×15` pixel ring ripples (`RIPPLE_RING`).
- **Wordmark Etch Renderer (`wordmarkCanvas`)**: Renders the `81×19` 5-tone `OMARCHY` wordmark (`laseretch`, `beams`, `decrypt`, `middleout`, and `sweep`), diagonal shimmer sweeps, and click-to-etch mode cycling.

### 2. Memory, CPU & GPU Optimizations
Traditional animated wallpapers in Omarchy play `.mp4` loops through `owed` + `owe-render` (FFmpeg/mpv decoding + GPU ring buffers). On this system, `owed.service` with a video loop measured **`846.3 MB`** memory (`peak: 914.8 MB`, `owe-render` RSS **`289 MB`**) and **`~3.4%` CPU**. **OMX-Base-theme** eliminates the video daemon completely inside the single existing `omarchy-shell` process:

- **Zero Video Daemon (`owed` / `owe-render` Bypass)**: `backgrounds/` ships two static PNG fallbacks (`1-omx-base-pixelfield.png` at **6.2 KB**, `2-omx-base-clean.png` at **3.5 KB**) and zero `.mp4` files. `owed` stays at `"engine": "shell"`, `owe-render` exits, and `owed` drops to **`4.0 MB` RSS**.
- **Zero Fullscreen Still Texture Cache (`~8 MB` Saved per Display)**: When `Background.qml` detects `1-omx-base-pixelfield.png` or `2-omx-base-clean.png`, it sets `BackgroundMedia.path = ""` so Qt does not decode or retain a `1920×1080` (`~8 MB`) or `4K` (`~33 MB`) `QImage` / `QQuickPixmapCache` texture behind `DesktopPixelField`.
- **Tiny Scaled Canvas Surfaces (`~123 KB` Total VRAM)**:
  - `fieldCanvas` (`1px`-per-cell) paints only `gridCols × gridRows` (`~175 × 98` px ≈ **`68 KB`** RGBA) scaled on the GPU via `Scale` (`smooth: false, antialiasing: false`).
  - `wordmarkCanvas` (`3×`-cell) renders strictly `243 × 57` px (`≈ 55 KB` RGBA instead of `896 × 210 ≈ 750 KB`), staying unallocated (`1×1`) in clean mode (`2-omx-base-clean.png`).
- **Low-Overhead `Timer` & Sparse Traversal**: Uses a `Timer` (`66 ms` / `15 FPS` idle, `33 ms` / `~30 FPS` during etch or ripples) instead of 60–144 Hz `FrameAnimation` vsync wakeups; precomputes typed arrays (`Float32Array`/`Uint8Array`/`SIN_LUT`) once in `rebuildGrid()`; skips ~60% dead-center black pixels via sparse `vigIdx`; bounds orb/ripple loops to `~24×24` / `15×15` boxes; merges runs with horizontal `ctx.fillRect` batching; and skips `wordmarkCanvas` repaints when settled.
- **Automatic `0%` CPU / GPU Sleep**: Pauses completely (`active = false`) whenever `sessionLocked`, `activeWorkspace.hasFullscreen`, `dpmsStatus === false`, `suspended`, or `Commons.Style.reduceMotion` is active.

| Setup | `owed.service` / `owe-render` | `quickshell` RSS | Steady-State CPU |
| --- | --- | --- | --- |
| Stock video loop (`1-synth-scape.mp4`) | `846.3 MB` (`owe-render`: `289 MB`) | `322.8 MB` | `~3.4%` (`owe-render`) |
| **OMX-Base-theme (`1-omx-base-pixelfield.png`)** | **`4.0 MB`** (`owe-render` stopped) | **`295.8 MB`** | **`~0.4%–0.6%` total (`6%–10%` of 1 core)** |

### 3. Theme + Plugin Dual Architecture (`clonedFrom: "omarchy.background"`)
Because Omarchy splits themes (`omarchy theme install`, reading root `colors.toml` + `backgrounds/`) and shell plugins (`omarchy plugin add`, reading root `manifest.json` + QML entry points), **OMX-Base-theme** places both cleanly at the repository root.
- Runs unprivileged inside `omarchy-shell` with Qt 6.12 qualified imports (`import qs.Commons as Commons`, `import qs.Ui as Ui`) and capability-scoped `root.shell` (`PluginShellApi`).
- Never edits `/usr/share/omarchy/`, starts no second Quickshell process, and falls back seamlessly to `Ui.BackgroundMedia` for all other Omarchy themes and wallpapers.

---

## Color Palette (`colors.toml`)

| Token | Hex | Role |
| --- | --- | --- |
| `background` / `dark_background` / `darker_background` | `#000000` | True OLED black surfaces |
| `lighter_background` | `#101421` | Elevated cards & popovers |
| `selection` | `#1f2a4a` | Focused selection fill |
| `foreground` / `bright_foreground` | `#b8c2e8` / `#dce4ff` | Crisp high-contrast text (`>11:1` on `#000000`) |
| `accent` / `blue` | `#7aa2f7` | TokyoLED electric blue |
| `cyan` / `bright_cyan` | `#0db9d7` / `#3ce7ff` | Electric cyan |
| `magenta` / `bright_magenta` | `#bb9af7` / `#cfaeff` | Neon lavender-violet |
| `red` / `bright_red` | `#f7768e` / `#ff7a93` | Neon rose |
| `green` / `bright_green` | `#9ece6a` / `#b9f27c` | Tokyo lime green |
| `yellow` / `orange` | `#e0af68` / `#ff9e64` | LED gold & tangerine |

---

## File Overview

| File | Purpose |
| --- | --- |
| `manifest.json` | Omarchy plugin manifest (`linuxfruitsaladai.omx-base-bg`, `clonedFrom: omarchy.background`, MIT) |
| `Background.qml` | Cloned `omarchy.background` service switching cleanly between `DesktopPixelField` and `Ui.BackgroundMedia` |
| `DesktopPixelField.qml` | Dual-canvas (`fieldCanvas` + `wordmarkCanvas`) renderer, orbs, ripples, etch modes, & auto-pause |
| `PixelFieldModel.js` | Noise generators, `8×8` Bayer matrix, `81×19` wordmark bitmap, `15×15` ripple ring, & 23 palettes |
| `colors.toml` | True-black OLED + TokyoLED color palette (drives terminal, Hyprland, btop, Neovim, VS Code, & shell themes) |
| `backgrounds/1-omx-base-pixelfield.png` | `1920×1080` static fallback/trigger for live PixelField **with** `OMARCHY` wordmark |
| `backgrounds/2-omx-base-clean.png` | `1920×1080` static fallback/trigger for live PixelField **without** wordmark |
| `preview.png`, `assets/` | `omarchy agent look theme` preview, pixel-art banner, and animated demo GIFs |
| `install.sh`, `uninstall.sh` | Staging-validated immutable installer and non-destructive, backed-up uninstaller |

---

## Installation & Usage

### Option 1: Install via Omarchy Plugin CLI (Recommended)
1. Disable the built-in `omarchy.background` provider and add the plugin:
   ```bash
   omarchy plugin disable omarchy.background
   omarchy plugin add https://github.com/linuxfruitsaladai/OMX-Base-theme.git --enable
   ```
2. Stage and apply the `omx-base` theme files + immutable permissions (`0444`):
   ```bash
   ~/.config/omarchy/plugins/linuxfruitsaladai.omx-base-bg/install.sh
   ```

### Option 2: Theme-Only Install (Static PixelField Wallpapers, No Plugin)
```bash
omarchy theme install https://github.com/linuxfruitsaladai/OMX-Base-theme.git
```

### Option 3: Local Clone Install
```bash
git clone https://github.com/linuxfruitsaladai/OMX-Base-theme.git
cd OMX-Base-theme
./install.sh
```

### Commands & Interactions
```bash
# Toggle between OMARCHY wordmark and clean PixelField mode
omarchy theme bg next

# Use stock app icons with no theme tint/overlay
omarchy icons set Original

# Single-click empty desktop: spawn a 15x15 pixel ripple
# Single-click center OMARCHY wordmark: cycle etch animation
# Double-click desktop (left / right): open wallpaper picker / theme switcher
```

### Customizing (Immutable Base Theme — Add as New Theme)
Bundled theme files in `~/.config/omarchy/themes/omx-base/` (`colors.toml`, `backgrounds/1-omx-base-pixelfield.png`, `backgrounds/2-omx-base-clean.png`, `preview.png`) are installed read-only (`0444`) so `omx-base` stays immutable and updates remain predictable:
- **Never edit `omx-base` in place.** Copy it as a new independent theme instead:
  ```bash
  cp -r ~/.config/omarchy/themes/omx-base ~/.config/omarchy/themes/my-tokyoled
  chmod -R u+w ~/.config/omarchy/themes/my-tokyoled
  # Edit ~/.config/omarchy/themes/my-tokyoled/colors.toml, then:
  omarchy theme set my-tokyoled
  ```
- To add extra wallpapers without modifying `omx-base`, place them in `~/.config/omarchy/backgrounds/omx-base/`.

### Updating
If installed via `omarchy plugin add`:
```bash
omarchy plugin update linuxfruitsaladai.omx-base-bg
~/.config/omarchy/plugins/linuxfruitsaladai.omx-base-bg/install.sh
```
If cloned manually:
```bash
git pull && ./install.sh
```
`install.sh` stages and runs `omarchy plugin validate` in a temporary directory before modifying `~/.config/omarchy/`, updates only bundled files as read-only (`0444` / `0555`), preserves any user-added files, and backs up locally modified bundled files to `~/.local/state/omarchy/backups/omx-base-<timestamp>/`.

### Safe Removal
Prompts for confirmation (or pass `--yes` for non-interactive runs), backs up any locally modified bundled files against `~/.local/state/omarchy/omx-base-installed.sha256` to `~/.local/state/omarchy/backups/omx-base-uninstall-<timestamp>/`, removes **only** bundled files (preserving any user-added files in `~/.config/omarchy/themes/omx-base` or `~/.config/omarchy/plugins/linuxfruitsaladai.omx-base-bg`), and restores `omarchy.background`:
```bash
./uninstall.sh
# Non-interactive:
./uninstall.sh --yes
```
If you added it via `omarchy plugin add`, you can also remove the plugin checkout directly:
```bash
omarchy plugin remove linuxfruitsaladai.omx-base-bg
omarchy plugin enable omarchy.background
omarchy restart shell
```

---

## Dependencies & License

- **Required**: Omarchy 4.5 / 4.6+ Quattro shell (`omarchy-shell` / `quickshell`), `Hyprland`, `jq`, and `imagemagick` (`magick identify` for still wallpaper dimension probing, matching stock `omarchy.background`).
- **License**: [MIT](LICENSE)
