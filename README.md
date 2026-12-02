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
compat    = "Dual root layout: works as an Omarchy Theme, Shell Plugin, or one-shot ./install.sh"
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

## Detailed Memory, CPU & GPU Saving Architecture

Traditional animated desktop wallpapers in Omarchy play `.mp4` loops through `owed` + `owe-render` (FFmpeg/mpv video decoding + GPU ring buffers). On this system, `owed.service` with a looping `.mp4` wallpaper measured **`846.3 MB`** memory (`peak: 914.8 MB`, `owe-render` RSS **`289 MB`**) and **`~3.4%` CPU**.

**OMX-Base-theme** eliminates the video daemon completely while delivering a crisp, interactive animated wallpaper inside the already-running `omarchy-shell` process:

### 1. Zero Video Daemon (`owed` / `owe-render` Bypass)
- `backgrounds/` ships two tiny static PNG fallbacks (`1-omx-base-pixelfield.png` at **6.2 KB** and `2-omx-base-clean.png` at **3.5 KB**) and **no `.mp4` loops or intros**.
- Because the active background is a `.png`, `owed` hands rendering to the shell (`"engine": "shell"`), `owe-render` exits completely, and `owed` drops to **`4.0 MB` RSS** (down from **`846.3 MB`**).

### 2. Zero Fullscreen Still Texture Cache (`~8 MB` Saved per Display)
- When `Background.qml` (`clonedFrom: "omarchy.background"`) detects `1-omx-base-pixelfield.png` or `2-omx-base-clean.png`, it sets `BackgroundMedia.path = ""`.
- Qt never decodes or retains a full `1920×1080` (`~8 MB`) or `4K` (`~33 MB`) `QImage` / `QQuickPixmapCache` texture behind the live `DesktopPixelField`.

### 3. Tiny Scaled Canvas Surfaces (`~123 KB` Total VRAM)
- **`fieldCanvas` (`1px`-per-cell)**: Instead of rasterizing a `1920×1080` (`~8 MB`) or `4K` (`~33 MB`) Canvas surface, `DesktopPixelField.qml` paints only `gridCols × gridRows` (`~175 × 98` pixels ≈ **`68 KB`** RGBA) and upscales on the GPU via `Scale` with `smooth: false, antialiasing: false`.
- **`wordmarkCanvas` (`3×`-cell)**: Sized strictly to `243 × 57` pixels (`≈ 55 KB` RGBA instead of `896 × 210 ≈ 750 KB`), keeping crisp `1/3`-cell `laseretch`, `beams`, `decrypt`, `middleout`, and `sweep` strokes. In clean mode (`2-omx-base-clean.png`), `wordmarkCanvas` stays unallocated (`1×1`).

### 4. Low-Overhead Frame Pacing & Sparse Traversal
- **`Timer` instead of `FrameAnimation`**: Avoids waking Qt's scenegraph on every 60–144 Hz vsync; ticks at **`66 ms` (`15 FPS`)** during calm ambient drift and steps up to **`33 ms` (`~30 FPS`)** only during intro, etch, or click ripples.
- **Precomputed Typed Arrays & LUTs**: `128×128` smoothed value noise, `4096`-entry hash noise, `8×8` Bayer thresholds, radial vignette weights, and a `256`-entry `SIN_LUT` are precomputed once in `rebuildGrid()`.
- **Sparse Vignette + Bounding-Box Passes**: Pass 1 iterates only over outer-vignette cells (`cf > 0.0012`, skipping the ~60% pure-black center); Pass 2 visits only the `~24×24` bounding box around each orb (using squared-distance falloff with zero `Math.sqrt`); Pass 3 visits only active `15×15` ripple rings; Pass 4 merges same-color runs via horizontal run-length `ctx.fillRect`.
- **Smart Wordmark Skip**: `wordmarkCanvas` repaints only during active etch, diagonal shimmer sweeps, or ripples — `0%` CPU while settled.

### 5. Automatic `0%` CPU / GPU Sleep
`DesktopPixelField` sets `active = false` (stopping its `Timer` completely) whenever any of the following hold:
- Screen is locked (`root.shell.sessionLocked`)
- A fullscreen window covers that monitor's workspace (`activeWorkspace.hasFullscreen`)
- Monitor DPMS is off (`dpmsStatus === false`)
- Background layer is suspended (`root.suspended`) or `Style.reduceMotion` is enabled

### Observed Resource Summary
| Setup | `owed.service` / `owe-render` | `quickshell` RSS | Steady-State CPU |
| --- | --- | --- | --- |
| Stock video loop (`1-synth-scape.mp4`) | `846.3 MB` (`owe-render`: `289 MB`) | `322.8 MB` | `~3.4%` (`owe-render`) |
| **OMX-Base-theme (`1-omx-base-pixelfield.png`)** | **`4.0 MB`** (`owe-render` stopped) | **`295.8 MB`** | **`~0.4%–0.6%` total (`6%–10%` of 1 core)** |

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

## Theme vs. Plugin: Repository Layout

Because Omarchy splits themes (`omarchy theme install`, expecting root `colors.toml` + `backgrounds/`) and shell plugins (`omarchy plugin add`, expecting root `manifest.json` + QML entry points), **OMX-Base-theme** ships both at the repository root:
- Installing **only as a theme** gives you the TokyoLED OLED colors and crisp static PixelField PNGs (`0%` animation overhead).
- Installing **both** (via `./install.sh` or `omarchy plugin add` + `install.sh`) also activates `linuxfruitsaladai.omx-base-bg` (`clonedFrom: "omarchy.background"`) for the live animated `OMX-LockScreen-LFS` wallpaper, while preserving normal `BackgroundMedia` image rendering for all other themes.

| File | Purpose |
| --- | --- |
| `colors.toml` | True-black OLED + TokyoLED color palette (generates terminal, Hyprland, btop, Neovim, VS Code, & shell colors) |
| `backgrounds/1-omx-base-pixelfield.png` | `1920×1080` static fallback/trigger for live PixelField **with** `OMARCHY` wordmark |
| `backgrounds/2-omx-base-clean.png` | `1920×1080` static fallback/trigger for live PixelField **without** wordmark |
| `manifest.json` | Omarchy plugin manifest (`linuxfruitsaladai.omx-base-bg`, `clonedFrom: omarchy.background`) |
| `Background.qml` | Cloned `omarchy.background` service switching cleanly between `DesktopPixelField` and `BackgroundMedia` |
| `DesktopPixelField.qml` | Dual-canvas (`fieldCanvas` + `wordmarkCanvas`) renderer, orbs, ripples, etch modes, & auto-pause |
| `PixelFieldModel.js` | Noise generators, `8×8` Bayer matrix, `81×19` wordmark bitmap, `15×15` ripple ring, & 23 palettes |
| `install.sh` / `uninstall.sh` | One-command installer and clean uninstaller restoring `omarchy.background` |

---

## Installation & Usage

### Recommended: Full Install (Theme + Animated PixelField Plugin)
```bash
git clone https://github.com/linuxfruitsaladai/OMX-Base-theme.git
cd OMX-Base-theme
./install.sh
```

### Alternative: Install via Omarchy Plugin CLI
```bash
omarchy plugin add https://github.com/linuxfruitsaladai/OMX-Base-theme.git --enable
~/.config/omarchy/plugins/linuxfruitsaladai.omx-base-bg/install.sh
```

### Theme-Only Install (Static PixelField Wallpapers, No Plugin)
```bash
omarchy theme install https://github.com/linuxfruitsaladai/OMX-Base-theme.git
```

### Tips & Commands
```bash
# Toggle between OMARCHY wordmark and clean PixelField mode:
omarchy theme bg next

# Use stock app icons with no theme tint/overlay:
omarchy icons set Original

# Single-click empty desktop: spawn a 15x15 pixel ripple
# Single-click center OMARCHY wordmark: cycle etch animation
# Double-click desktop (left / right): open wallpaper picker / theme switcher
```

### Customizing (Immutable Base Theme — Add as New Theme)
Bundled theme files in `~/.config/omarchy/themes/omx-base/` (`colors.toml`, `backgrounds/1-omx-base-pixelfield.png`, `backgrounds/2-omx-base-clean.png`, `preview.png`) are installed read-only (`0444`) so `omx-base` stays immutable and updates remain predictable:
- **Never edit `omx-base` in place.** Instead, copy it as a new independent theme:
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
`install.sh` validates the plugin in a temporary staging directory before touching `~/.config/omarchy/`, updates only the bundled files as read-only (`0444`/`0555`), preserves any user-added files, and backs up any locally modified bundled files to `~/.local/state/omarchy/backups/omx-base-<timestamp>/`.

### Removal
Prompts for confirmation (or pass `--yes` for non-interactive runs), backs up any locally modified bundled files to `~/.local/state/omarchy/backups/omx-base-uninstall-<timestamp>/`, removes **only** bundled files (preserving any user-added files in `~/.config/omarchy/themes/omx-base` or `~/.config/omarchy/plugins/linuxfruitsaladai.omx-base-bg`), and restores Omarchy's built-in `omarchy.background` plugin:
```bash
./uninstall.sh
# Non-interactive:
./uninstall.sh --yes
```

---

## Dependencies & License

- **Required**: Omarchy (`omarchy-shell` / `quickshell`, `jq`, `Hyprland`).
- **License**: [MIT](LICENSE)
