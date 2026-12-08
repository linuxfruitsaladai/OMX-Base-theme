<p align="center">
  <img src="assets/omx-base-banner.png" alt="OMX-Base-theme pixel-art banner" width="100%" />
</p>

<h1 align="center">🥗🎨 OMX-Base-theme</h1>

<p align="center">
  <b>True-black OLED Omarchy theme + 328+ color variations + 5–100 color PixelField Studio + custom wordmark wallpaper generator.</b><br />
  <sub>A dual-format Omarchy theme (<code>omx-base</code>) and interactive shell plugin extension (<code>linuxfruitsaladai.omx-base-bg</code>) powered by <a href="https://github.com/linuxfruitsaladai/OMX-LockScreen-LFS">OMX-LockScreen-LFS</a>'s Bayer-dithered pixel field, freshly tossed by <b>LinuxFruitSalad-HAZK</b>.</sub>
</p>

---

### 🧪 What's in the Salad Bowl?

```toml
[recipe]
palette   = "True-black OLED (#000000) + vivid TokyoLED neon accents + 328+ built-in studio presets"
studio    = "Interactive Bar Widget + Overlay Studio: 5-100 color sets, HSL/Dual-Tone/Prism mixer & Randomize"
wordmark  = "Rename the pixel wordmark live (OMARCHY -> anything you type!) or toggle Clean Mode"
wallpaper = "Export any custom color + wordmark combo as a ~5-10 KB 1920x1080 PNG & pick it anywhere"
diet      = "0 video daemons, ~123 KB Canvas VRAM, 0.4%-0.6% CPU idle, 0% CPU when fullscreen/locked"
compat    = "Omarchy 4.5 / 4.6+ dual root layout: GitHub Plugin Add, Theme Install, or ./install.sh"
```

---

## Showcase

### 1. Vivid TokyoLED OLED Desktop & Theme Preview
Pure `#000000` OLED surfaces paired with high-contrast `#b8c2e8` / `#dce4ff` text (`>11:1` contrast) and saturated TokyoLED syntax, border, and bar accents inspired by [`omarchy-tokyoled-theme`](https://github.com/Justin-De-Sio/omarchy-tokyoled-theme).

![OMX-Base-theme desktop preview](preview.png)

### 2. Interactive PixelField Engine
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
      <sub><b>3. Wordmark / Clean &amp; Live Sync</b></sub>
    </td>
  </tr>
</table>

### 3. Five More Color Variations & Multi-Color Studio Demos
Every variation ships as a tiny `1920×1080` indexed PNG (for zero-daemon live rendering + static picker previews), and **Prism / Mixture** lets you stretch any palette across **5 to 100 colors** with your own **custom pixel wordmark**.

<table>
  <tr>
    <td align="center" width="33%">
      <img src="assets/demo-variant-cyan.gif" alt="Electric Cyan PixelField variation" width="100%" />
      <br />
      <sub><b>Electric Cyan</b> (<code>#0db9d7</code>)</sub>
    </td>
    <td align="center" width="33%">
      <img src="assets/demo-variant-violet.gif" alt="Neon Violet PixelField variation" width="100%" />
      <br />
      <sub><b>Neon Violet</b> (<code>#bb9af7</code>)</sub>
    </td>
    <td align="center" width="33%">
      <img src="assets/demo-variant-rose.gif" alt="Neon Rose PixelField variation" width="100%" />
      <br />
      <sub><b>Neon Rose</b> (<code>#f7768e</code>)</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="assets/demo-variant-emerald.gif" alt="Tokyo Emerald PixelField variation" width="100%" />
      <br />
      <sub><b>Tokyo Emerald</b> (<code>#9ece6a</code>)</sub>
    </td>
    <td align="center" width="50%">
      <img src="assets/demo-variant-prism.gif" alt="32-Color Prism spectrum with custom OMX-STUDIO wordmark" width="100%" />
      <br />
      <sub><b>32-Color Prism + Custom Wordmark</b> (<code>OMX-STUDIO</code>)</sub>
    </td>
  </tr>
</table>

---

## What the Plugin Extension Adds

- **Bar Widget (`BarWidget.qml`)**: Drops a compact palette icon with a live accent-color dot right into your Omarchy bar (`right` section by default).
  - **Left-click**: Open / close **OMX-Base Studio**
  - **Right-click**: Cycle live through the **328 color variations**
  - **Middle-click**: Toggle **Wordmark** vs **Clean Mode**
- **OMX-Base Studio (`Panel.qml`)**: Summonable via bar click, middle-click on the desktop, or `omarchy-shell shell summon linuxfruitsaladai.omx-base-bg`.
  - **Variations (`328`)**: Filterable by search or category (`All`, `Neon`, `Dual-Tone`, `Prism`, `Atmospheric`, `Classics`, `Pastel & Day`).
  - **Creator**: Dial in custom **Base Background**, **Primary Accent** (Hue/Sat/Light/Hex), **Secondary Tint**, and 6 harmony modes (`classic`, `dualtone`, `mixture`, `prism`, `neon`, `subtle`), or mash **Randomize** for instant multi-hue spectrums (never boring shades of one color!).
  - **Color Set (`5–100`)**: Slide smoothly from a classic **5-color** ramp up to a **100-color** multi-hue gradient spectrum.
  - **Rename Wordmark**: Type anything up to 24 characters (`A–Z`, `0–9`, `- _ . : / + ! ? * #`) to etch your own pixel wordmark live on the desktop and inside exported PNGs.
  - **Save & Choose Wallpapers**: Click **Save** or **Save & Set Wallpaper** to render a crisp `1920×1080` indexed PNG (`~5–10 KB`) into `~/.config/omarchy/backgrounds/<theme>/` via `render_wallpaper.py`, then switch, remix, or delete variants in the **Wallpapers** tab or Omarchy's native picker.

---

## How It Works (Under the Hood)

1. **Pixel Field Engine (`PixelFieldModel.js` & `DesktopPixelField.qml`)**: Ported from [OMX-LockScreen-LFS](https://github.com/linuxfruitsaladai/OMX-LockScreen-LFS) (`128×128` smoothed value noise, `8×8` Bayer dithering, dual Lissajous ambient orbs, `15×15` pixel ring ripples, 5 etch modes, plus a dynamic `7×11` geometric pixel font for custom wordmarks).
2. **Zero Video Daemon & Tiny VRAM (`Background.qml`)**: Replaces `owed` / `owe-render` video loops (`~846 MB` RSS) with tiny static indexed PNG triggers in `backgrounds/` (`3.5–6.2 KB` each), releasing full-screen texture caches (`BackgroundMedia.path = ""`) and running strictly inside the single `omarchy-shell` process (`~123 KB` Canvas VRAM, `0%` CPU when locked, fullscreen, or DPMS off).
3. **Dual Theme + Multi-Kind Plugin (`manifest.json`)**: Declares `"kinds": ["service", "bar-widget", "panel"]` with `"clonedFrom": "omarchy.background"`, so enabling it automatically swaps out `omarchy.background`, adds the bar widget, and exposes the Studio overlay while preserving normal `Ui.BackgroundMedia` behavior for all non-PixelField wallpapers.

---

## GitHub Installation & Updating (Checked & Fixed)

### Option 1: Install Directly from GitHub via Omarchy Plugin CLI (Recommended)

> **Migrating from an old local `./install.sh` copy?**
> `omarchy plugin add` refuses to overwrite a non-git folder with the same plugin ID. Remove the old local copy first so GitHub owns it cleanly:
> ```bash
> omarchy plugin remove linuxfruitsaladai.omx-base-bg --yes || ./uninstall.sh --yes
> ```

1. **Add and enable the plugin straight from GitHub** (`--enable` automatically disables `omarchy.background` via `clonedFrom` and places the studio icon in your bar):
   ```bash
   omarchy plugin add https://github.com/linuxfruitsaladai/OMX-Base-theme.git --enable
   ```
2. **Install the immutable `omx-base` OLED theme + 9 colored wallpapers** (safe to run inside the git checkout — `install.sh` detects `.git` and leaves your plugin checkout writable for future `omarchy plugin update` pulls!):
   ```bash
   ~/.config/omarchy/plugins/linuxfruitsaladai.omx-base-bg/install.sh
   ```

### Option 2: Theme-Only Install from GitHub (Static Wallpapers, No Plugin)
```bash
omarchy theme install https://github.com/linuxfruitsaladai/OMX-Base-theme.git
```

### Option 3: Local Clone Install
```bash
git clone https://github.com/linuxfruitsaladai/OMX-Base-theme.git
cd OMX-Base-theme
./install.sh
```

### Updating from GitHub
If installed via `omarchy plugin add`:
```bash
omarchy plugin update linuxfruitsaladai.omx-base-bg
~/.config/omarchy/plugins/linuxfruitsaladai.omx-base-bg/install.sh
omarchy-shell shell reloadPlugins
```
If cloned manually:
```bash
git pull && ./install.sh
```

### Safe Removal
- **GitHub-installed (`omarchy plugin add`)**:
  ```bash
  ./uninstall.sh --yes
  # Or remove the plugin checkout directly (restores omarchy.background):
  omarchy plugin remove linuxfruitsaladai.omx-base-bg
  ```
- **Local clone (`./install.sh`)**:
  ```bash
  ./uninstall.sh --yes
  ```
`uninstall.sh` backs up any locally modified bundled files against `~/.local/state/omarchy/omx-base-installed.sha256` into `~/.local/state/omarchy/backups/`, preserves any custom user wallpapers you created, and restores `omarchy.background`.

---

## Commands & Interactions

```bash
# Open OMX-Base Color & Wallpaper Studio (or click bar palette icon / middle-click desktop)
omarchy-shell shell summon linuxfruitsaladai.omx-base-bg

# Cycle through the 9 bundled colored PixelField wallpapers & clean mode
omarchy theme bg next

# Use stock app icons with no theme tint/overlay
omarchy icons set Original

# Desktop mouse shortcuts:
#   Single-click empty desktop     -> spawn 15x15 pixel ripple
#   Single-click center wordmark   -> cycle etch animation mode
#   Middle-click desktop           -> open OMX-Base Studio
#   Double-click desktop (L / R)   -> wallpaper picker / theme switcher
```

---

## Step-by-Step: Hack, Push to GitHub & Update Omarchy Plugins for Verification

Want to tweak colors, add new presets, hack on the Studio QML, push to GitHub, and verify it through Omarchy's real plugin pipeline? Follow these 4 steps:

### Step 1 — Change Stuff Locally
Pick what you want to modify in your working repository (for example `~/Projects AG/Omx-BAse` or your fork):
- **Add/edit color palettes, wordmark pixel font, or harmony math**: [PixelFieldModel.js](PixelFieldModel.js)
- **Tweak the Studio panel UI, sliders, tabs, or buttons**: [Panel.qml](Panel.qml) & [i18n/en.json](i18n/en.json)
- **Adjust the status-bar icon or click actions**: [BarWidget.qml](BarWidget.qml)
- **Modify the desktop PixelField renderer or multi-color distribution**: [DesktopPixelField.qml](DesktopPixelField.qml)
- **Change background service wiring or saved variant storage**: [Background.qml](Background.qml)
- **Adjust the 4-bit/8-bit PNG wallpaper generator**: [render_wallpaper.py](render_wallpaper.py)
- **Edit base OLED terminal/Hyprland/editor colors**: [colors.toml](colors.toml)

### Step 2 — Validate Locally Before Pushing
Never push broken QML or manifests to `main` — run the exact checks `omarchy plugin add` enforces:
```bash
# 1. Validate manifest schema, entry points, and symlink safety
omarchy plugin validate .

# 2. Lint QML & verify shell/Python scripts
/usr/lib/qt6/bin/qmllint -I /usr/share/omarchy/shell BarWidget.qml Panel.qml Background.qml DesktopPixelField.qml
bash -n install.sh uninstall.sh
python3 -m py_compile render_wallpaper.py
jq -e . manifest.json >/dev/null && jq -e . i18n/en.json >/dev/null

# 3. Preview the bar widget offscreen / on a strip of bar
omarchy agent look plugin .

# 4. Optional local install smoke test before pushing
./install.sh
```

### Step 3 — Commit & Push Changes to GitHub
```bash
# Inspect changed & untracked files
git status

# Stage your edits (double-check no temp files snuck in)
git add -A
git commit -m "feat: describe your OMX-Base tweak"

# Push to GitHub main
git push origin main
```

### Step 4 — Update the Installed Omarchy Plugin from GitHub & Verify Live
Now test the real user upgrade path using Omarchy's plugin updater:
```bash
# 1. Pull your pushed GitHub commit into ~/.config/omarchy/plugins/linuxfruitsaladai.omx-base-bg
#    (If you previously used ./install.sh instead of `omarchy plugin add`, switch once with:
#     ./uninstall.sh --yes && omarchy plugin add https://github.com/linuxfruitsaladai/OMX-Base-theme.git --enable)
omarchy plugin update linuxfruitsaladai.omx-base-bg --yes

# 2. If you also updated colors.toml, backgrounds/*.png, or install/uninstall scripts, sync the theme:
~/.config/omarchy/plugins/linuxfruitsaladai.omx-base-bg/install.sh

# 3. Reload plugins and verify plugin state
omarchy-shell shell reloadPlugins
omarchy plugin list --json | jq '.[] | select(.id == "linuxfruitsaladai.omx-base-bg")'

# 4. Visually check the bar widget & summon the Studio panel live
omarchy agent look plugin ~/.config/omarchy/plugins/linuxfruitsaladai.omx-base-bg
omarchy-shell shell summon linuxfruitsaladai.omx-base-bg

# 5. Confirm zero QML/scene warnings in omarchy-shell logs
journalctl --user --since "1 minute ago" --no-pager | grep -iE "omx-base|RangeError|ERROR" || echo "Clean!"
```

---

## File Overview

| File | Purpose |
| --- | --- |
| `manifest.json` | Omarchy plugin manifest (`linuxfruitsaladai.omx-base-bg`, `service` + `bar-widget` + `panel`, `clonedFrom: omarchy.background`) |
| `Background.qml` | Cloned `omarchy.background` service switching between `DesktopPixelField` and `Ui.BackgroundMedia`, plus state/variant persistence |
| `BarWidget.qml` | Status-bar palette button with live accent dot |
| `Panel.qml` | **OMX-Base Studio** overlay (`Variations (328)`, `Creator`, `Wallpapers`, 5–100 color set slider, custom wordmark input, Save/Set) |
| `DesktopPixelField.qml` | Dual-canvas (`fieldCanvas` + `wordmarkCanvas`) renderer, 5–100 color distribution, custom wordmark grid, orbs, ripples, & auto-pause |
| `PixelFieldModel.js` | Noise & Bayer engine, `81×19` OMARCHY bitmap, `7×11` pixel font, 328 presets, multi-hue randomizer, & HSL/Prism ramp builder |
| `render_wallpaper.py` | Zero-dependency Python stdlib renderer writing 4-bit/8-bit indexed `1920×1080` PixelField PNGs (`~4–10 KB`) |
| `i18n/en.json` | Live-reloadable translation catalog for `BarWidget.qml` and `Panel.qml` |
| `colors.toml` | True-black OLED + TokyoLED color palette (drives terminal, Hyprland, btop, Neovim, VS Code, & shell themes) |
| `backgrounds/1..9-*.png` | 9 curated `1920×1080` PixelField wallpapers (TokyoLED Blue, Clean, Cyan, Violet, Rose, Emerald, Amber, Crimson, OLED Silver) |
| `preview.png`, `assets/` | Theme preview, banner, 3 engine GIFs, and 5 color-variation GIFs |
| `install.sh`, `uninstall.sh` | Staging-validated immutable installer (git-checkout safe!) and backed-up uninstaller |

---

## Dependencies & License

- **Required**: Omarchy 4.5 / 4.6+ Quattro shell (`omarchy-shell` / `quickshell`), `Hyprland`, `jq`, `python3` (stdlib only), and `imagemagick` (`magick identify`).
- **License**: [MIT](LICENSE)
