<p align="center">
  <img src="assets/omx-base-banner.png" alt="OMX-Base-theme pixel-art banner" width="100%" />
</p>

<h1 align="center">🥗🎨 OMX-Base-theme</h1>

<p align="center">
  <b>True-black OLED Omarchy theme + 500 mixed/mono/dual/quirky 1–5 color palettes + independent Wallpaper, Lock Screen &amp; LUKS Boot sync.</b><br />
  <sub>A cohesive Omarchy theme (<code>omx-base</code>) and multi-plugin shell suite combining <code>linuxfruitsaladai.omx-base-bg</code>, <a href="https://github.com/linuxfruitsaladai/OMX-LockScreen-LFS">OMX-LockScreen-LFS</a>, and <a href="https://github.com/linuxfruitsaladai/OMX-Lukspage">OMX-Lukspage</a>, freshly tossed by <b>LinuxFruitSalad-HAZK</b>.</sub>
</p>

---

### 🧪 What's in the Salad Bowl?

```toml
[recipe]
palette   = "True-black OLED (#000000) + 10M-color 24-bit OKLCH spectrum + 500 curated 1-5 color variations"
studio    = "5-tab Studio: Variations (500), 10M Randomizer & 2D Spectrum Picker, Creator (1-5 colors), Wallpapers (7 prebuilt), Plugins"
cohesion  = "Set Wallpaper, Lock Screen (OMX-LockScreen-LFS), and LUKS Boot Page (OMX-Lukspage) independently or all 3 together"
wordmark  = "Rename the pixel wordmark live (OMARCHY -> anything you type!) or toggle Clean Mode per target"
wallpaper = "Export any 1-5 color + wordmark combo as a compact 1920x1080 indexed PNG (7 prebuilt bundled)"
diet      = "0 video daemons, ~123 KB Canvas VRAM, 0.4%-0.6% CPU idle, 0% CPU when fullscreen/locked"
compat    = "Omarchy 4.5 / 4.6+ suite: GitHub Plugin Add, Theme Install, or ./install.sh [--only bg,lock,luks]"
```

---

## Showcase

### 1. Vivid TokyoLED OLED Desktop & Theme Preview
Pure `#000000` OLED surfaces paired with high-contrast `#b8c2e8` / `#dce4ff` text (`>11:1` contrast) and saturated TokyoLED syntax, border, and bar accents inspired by [`omarchy-tokyoled-theme`](https://github.com/Justin-De-Sio/omarchy-tokyoled-theme).

![OMX-Base-theme desktop preview](preview.png)

### 2. Guided Setup, Independent Targets & OMX-Base Studio
Set **Wallpaper**, **Lock Screen (`OMX-LockScreen-LFS`)**, and **LUKS Boot (`OMX-Lukspage`)** independently or sync **All 3 Together** inside **OMX-Base Studio**:

![OMX-Base Suite Quick Setup & Independent Target Configuration](assets/demo-studio-workflow.gif)

### 3. Interactive PixelField Engine & 1–5c Quirky Palettes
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

<p align="center">
  <img src="assets/demo-quirky-5c.gif" alt="500 curated 1-5c Mono, Dual-Color, Triadic & Quirky OKLab/OKLCH palettes" width="780" />
  <br />
  <sub><b>1–5c Quirky, Mono, Dual-Tone &amp; 10M OKLab/OKLCH Spectrum Showcase</b></sub>
</p>

### 4. Bundled Variation Previews
Every prebuilt variation ships as a tiny `1920×1080` indexed PNG (for zero-daemon live rendering + static picker previews), and the **500 Curated Variations + 10M Randomizer** let you explore **1 to 5 colors** across any harmony with your own **custom pixel wordmark**.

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

## What the Plugin Suite Adds

- **Bar Widget (`BarWidget.qml`)**: Drops a compact palette icon with a live accent-color dot right into your Omarchy bar (`right` section by default).
  - **Left-click**: Open / close **OMX-Base Studio**
  - **Right-click**: Cycle live through the **500 color variations**
  - **Middle-click**: Toggle **Wordmark** vs **Clean Mode**
- **OMX-Base Studio (`Panel.qml`)**: Summonable via bar click, middle-click on the desktop, or `omarchy-shell shell summon linuxfruitsaladai.omx-base-bg`.
  - **Variations (`500`)**: Curated **Mixed**, **Mono**, **Dual-Color**, **Quirky**, **Neon**, **Pastel & Day**, and **Classics** palettes (1–5 colors each) plus your saved custom variations.
  - **10M Randomizer (`ChooserTab.qml` + `SpectrumPicker.qml`)**: Interactive **2D Continuous 24-bit OKLCH Spectrum Picker** across the 10-million-color human-visible gamut, plus a **Randomized Color Chooser** (`1–5` colors) with Backdrop filters, Harmony filters, channel locks (`Lock Bg`, `Lock Accent`, `Lock Sec`), contrast readout, and **Save Variation**.
  - **Creator**: Dial in custom **Base Background**, **Primary Accent**, **Secondary Tint**, and **13 harmony modes** (`classic`, `dualtone`, `mixture`, `prism`, `neon`, `subtle`, `complementary`, `split`, `triadic`, `tetradic`, `analogous`, `spectrum`, `quirky`), or mash **Randomize** for full-spectrum `1–5` color combinations.
  - **Color Set (`1–5`)**: Pick **1** (pure Mono), **2** (Dual-Color), **3**, **4**, or **5** colors max.
  - **Independent or Together Targets (`PluginsTab.qml`)**: Set **Wallpaper**, **Lock Screen (`plugins/omx-lockscreen-lfs`)**, and **LUKS Boot Page (`plugins/omx-lukspage`)** independently with their own palette/wordmark/etch settings, or toggle **All 3 Together**.
  - **Rename Wordmark**: Type anything up to 24 characters (`A–Z`, `0–9`, `- _ . : / + ! ? * #`) to etch your own pixel wordmark live per target and inside exported PNGs.
  - **Save & Choose Wallpapers**: Ships **7 prebuilt wallpapers** and lets you render custom `1920×1080` indexed PNGs (`1–5` colors) into `~/.config/omarchy/backgrounds/<theme>/` via `render_wallpaper.py`.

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
2. **Install the immutable `omx-base` OLED theme + 7 prebuilt wallpapers** (safe to run inside the git checkout — `install.sh` detects `.git` and leaves your plugin checkout writable for future `omarchy plugin update` pulls! Pass `--only bg`, `lock`, `luks` or omit for the suite):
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

# Cycle through the 7 prebuilt PixelField wallpapers & clean mode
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
| `manifest.json` | Root Omarchy plugin manifest (`linuxfruitsaladai.omx-base-bg`, `service` + `bar-widget` + `panel`, `clonedFrom: omarchy.background`) |
| `Background.qml` | Cloned `omarchy.background` service managing desktop PixelField, shared `state.json` target sync, and companion plugin lifecycle |
| `BarWidget.qml` | Status-bar palette button with live accent dot |
| `Panel.qml` | **OMX-Base Studio** overlay (`Variations (500)`, `10M Randomizer`, `Creator`, `Wallpapers (7)`, `Plugins`, `1–5` color set, custom wordmark) |
| `SpectrumPicker.qml`, `ChooserTab.qml`, `PluginsTab.qml` | 2D continuous 24-bit OKLCH spectrum canvas, 10M Randomized Color Chooser, and independent/synced Desktop, Lock & LUKS manager |
| `DesktopPixelField.qml` | Dual-canvas (`fieldCanvas` + `wordmarkCanvas`) renderer, `1–5` color stops, custom wordmark grid, orbs, ripples, & auto-pause |
| `PixelFieldModel.js` | Noise & Bayer engine, OKLab/OKLCH 10M-color perceptual math, `7×11` pixel font, `500` presets, `13` harmonies (`quirky`), & full-spectrum randomizers |
| `plugins/omx-lockscreen-lfs/` | Integrated `OMX-LockScreen-LFS` (`clonedFrom: omarchy.lock`, `keepLoaded: true`) watching shared `state.json` live |
| `plugins/omx-lukspage/` | Integrated `OMX-Lukspage` boot splash (`SHA256SUMS`-verified initramfs hook/UI + live preview watching `state.json`) |
| `render_wallpaper.py` | Zero-dependency Python stdlib renderer writing 4-bit/8-bit indexed `1920×1080` PixelField PNGs (`1–5` OKLab/OKLCH stops) |
| `i18n/en.json` | Live-reloadable translation catalog for `BarWidget.qml`, `Panel.qml`, `ChooserTab.qml`, and `PluginsTab.qml` |
| `colors.toml` | True-black OLED + TokyoLED color palette (drives terminal, Hyprland, btop, Neovim, VS Code, & shell themes) |
| `backgrounds/1..6,9-*.png` | 7 curated `1920×1080` PixelField wallpapers (TokyoLED Blue, Clean, Cyan, Violet, Rose, Emerald, OLED Silver) |
| `preview.png`, `assets/` | Theme preview, banner, setup/5c-quirky GIFs, 3 engine GIFs, and 5 color-variation GIFs |
| `install.sh`, `uninstall.sh` | Staging-validated immutable installer (`--only bg,lock,luks` or all together) and backed-up uninstaller |

---

## Dependencies & License

- **Required**: Omarchy 4.5 / 4.6+ Quattro shell (`omarchy-shell` / `quickshell`), `Hyprland`, `jq`, `python3` (stdlib only), and `imagemagick` (`magick identify`).
- **License**: [MIT](LICENSE)
