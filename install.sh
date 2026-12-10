#!/bin/bash
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_SLUG="omx-base"
THEME_DEST="$HOME/.config/omarchy/themes/$THEME_SLUG"
PLUGIN_ID="linuxfruitsaladai.omx-base-bg"
PLUGIN_DEST="$HOME/.config/omarchy/plugins/$PLUGIN_ID"
LOCK_PLUGIN_ID="linuxfruitsaladai.omx-lockscreen-lfs"
LOCK_PLUGIN_DEST="$HOME/.config/omarchy/plugins/$LOCK_PLUGIN_ID"
LUKS_PLUGIN_ID="linuxfruitsaladai.omx-lukspage"
LUKS_PLUGIN_DEST="$HOME/.config/omarchy/plugins/$LUKS_PLUGIN_ID"
STATE_DIR="$HOME/.local/state/omarchy"
LEDGER_FILE="$STATE_DIR/omx-base-installed.sha256"
BACKUP_ROOT="$STATE_DIR/backups"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$BACKUP_ROOT/omx-base-$TIMESTAMP"
BACKUP_USED=0

INSTALL_BG=1
INSTALL_LOCK=1
INSTALL_LUKS=1

while (( $# > 0 )); do
  case "$1" in
    --only)
      shift
      [[ -n "${1:-}" ]] || { echo "Error: --only requires a comma-separated list (bg,lock,luks)" >&2; exit 2; }
      INSTALL_BG=0; INSTALL_LOCK=0; INSTALL_LUKS=0
      IFS=',' read -r -a _parts <<<"$1"
      for _p in "${_parts[@]}"; do
        case "${_p,,}" in
          bg|base|desktop) INSTALL_BG=1 ;;
          lock|lockscreen) INSTALL_LOCK=1 ;;
          luks|lukspage|boot) INSTALL_LUKS=1 ;;
          all) INSTALL_BG=1; INSTALL_LOCK=1; INSTALL_LUKS=1 ;;
          *) echo "Unknown --only target: $_p" >&2; exit 2 ;;
        esac
      done
      ;;
    --no-lock) INSTALL_LOCK=0 ;;
    --no-luks) INSTALL_LUKS=0 ;;
    --no-bg) INSTALL_BG=0 ;;
    -h|--help)
      cat <<'USAGE'
Usage: ./install.sh [--only bg,lock,luks] [--no-bg] [--no-lock] [--no-luks]

Installs the immutable omx-base OLED theme and the OMX-Base plugin suite
(Desktop Studio/Background, LockScreen-LFS, and Lukspage companion plugin)
individually or together into ~/.config/omarchy/.
USAGE
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 2
      ;;
  esac
  shift
done

BACKGROUND_FILES=(
  "backgrounds/1-omx-base-pixelfield.png"
  "backgrounds/2-omx-base-clean.png"
  "backgrounds/3-omx-base-cyan-pixelfield.png"
  "backgrounds/4-omx-base-violet-pixelfield.png"
  "backgrounds/5-omx-base-rose-pixelfield.png"
  "backgrounds/6-omx-base-emerald-pixelfield.png"
  "backgrounds/7-omx-base-amber-pixelfield.png"
  "backgrounds/8-omx-base-crimson-pixelfield.png"
  "backgrounds/9-omx-base-monochrome-pixelfield.png"
)

THEME_FILES=(
  "colors.toml"
  "preview.png"
  "${BACKGROUND_FILES[@]}"
)

LOCK_PLUGIN_FILES=(
  "manifest.json"
  "AppearanceRow.qml"
  "EnrollRing.qml"
  "FaceGlyph.qml"
  "FingerprintModel.js"
  "LockView.qml"
  "PixelField.qml"
  "PixelFieldModel.js"
  "Polkit.qml"
  "PolkitModel.js"
  "Service.qml"
  "SettingRow.qml"
  "Settings.qml"
  "install.sh"
  "LICENSE"
  "README.md"
)

LUKS_PLUGIN_FILES=(
  "manifest.json"
  "Service.qml"
  "SHA256SUMS"
  "install.sh"
  "uninstall.sh"
  "preview.qml"
  "preview.sh"
  "LICENSE"
  "README.md"
  "hook/omx-lukspage"
  "hook/zz-omx-lukspage.conf"
  "ui/Eye.qml"
  "ui/Keyboard.qml"
  "ui/Layouts.qml"
  "ui/Password.qml"
  "ui/PixelField.qml"
  "ui/PixelFieldModel.js"
  "ui/Splash.qml"
  "ui/SplashColors.qml"
  "ui/shell.qml"
)

PLUGIN_FILES=(
  "manifest.json"
  "Background.qml"
  "DesktopPixelField.qml"
  "PixelFieldModel.js"
  "BarWidget.qml"
  "Panel.qml"
  "SpectrumPicker.qml"
  "ChooserTab.qml"
  "PluginsTab.qml"
  "render_wallpaper.py"
  "i18n/en.json"
  "${BACKGROUND_FILES[@]}"
  "install.sh"
  "uninstall.sh"
  "LICENSE"
  "README.md"
)
for rel in "${LOCK_PLUGIN_FILES[@]}"; do
  PLUGIN_FILES+=("plugins/omx-lockscreen-lfs/$rel")
done
for rel in "${LUKS_PLUGIN_FILES[@]}"; do
  PLUGIN_FILES+=("plugins/omx-lukspage/$rel")
done

STAGE_DIR="$(mktemp -d)"
trap 'rm -rf "$STAGE_DIR"' EXIT

# 1. Stage bundled files and validate BEFORE modifying any user directory.
mkdir -p "$STAGE_DIR/theme/backgrounds" \
  "$STAGE_DIR/plugin/backgrounds" \
  "$STAGE_DIR/plugin/i18n" \
  "$STAGE_DIR/plugin/plugins/omx-lockscreen-lfs" \
  "$STAGE_DIR/plugin/plugins/omx-lukspage/hook" \
  "$STAGE_DIR/plugin/plugins/omx-lukspage/ui" \
  "$STAGE_DIR/lockscreen" \
  "$STAGE_DIR/lukspage/hook" \
  "$STAGE_DIR/lukspage/ui"

if (( INSTALL_BG )); then
  for rel in "${THEME_FILES[@]}"; do
    src="$SRC_DIR/$rel"
    [[ -f "$src" && ! -L "$src" ]] || { echo "Missing or invalid bundled theme file: $rel" >&2; exit 1; }
    cp "$src" "$STAGE_DIR/theme/$rel"
  done

  for rel in "${PLUGIN_FILES[@]}"; do
    src="$SRC_DIR/$rel"
    [[ -f "$src" && ! -L "$src" ]] || { echo "Missing or invalid bundled plugin file: $rel" >&2; exit 1; }
    mkdir -p "$(dirname "$STAGE_DIR/plugin/$rel")"
    cp "$src" "$STAGE_DIR/plugin/$rel"
  done
  omarchy plugin validate "$STAGE_DIR/plugin"
fi

if (( INSTALL_LOCK )); then
  for rel in "${LOCK_PLUGIN_FILES[@]}"; do
    src="$SRC_DIR/plugins/omx-lockscreen-lfs/$rel"
    [[ -f "$src" && ! -L "$src" ]] || { echo "Missing or invalid LockScreen file: $rel" >&2; exit 1; }
    cp "$src" "$STAGE_DIR/lockscreen/$rel"
  done
  omarchy plugin validate "$STAGE_DIR/lockscreen"
fi

if (( INSTALL_LUKS )); then
  for rel in "${LUKS_PLUGIN_FILES[@]}"; do
    src="$SRC_DIR/plugins/omx-lukspage/$rel"
    [[ -f "$src" && ! -L "$src" ]] || { echo "Missing or invalid Lukspage file: $rel" >&2; exit 1; }
    mkdir -p "$(dirname "$STAGE_DIR/lukspage/$rel")"
    cp "$src" "$STAGE_DIR/lukspage/$rel"
  done
  omarchy plugin validate "$STAGE_DIR/lukspage"
  (cd "$STAGE_DIR/lukspage" && sha256sum -c --strict SHA256SUMS >/dev/null)
fi

backup_if_modified() {
  local dest="$1"
  local staged="$2"
  local label="$3"

  [[ -e "$dest" ]] || return 0
  if cmp -s "$dest" "$staged"; then
    return 0
  fi

  mkdir -p "$(dirname "$BACKUP_DIR/$label")"
  cp -a "$dest" "$BACKUP_DIR/$label"
  BACKUP_USED=1
}

install_immutable_file() {
  local staged="$1"
  local dest="$2"
  local mode="$3"

  mkdir -p "$(dirname "$dest")"
  rm -f "$dest"
  install -m "$mode" "$staged" "$dest"
}

is_exec_rel() {
  case "$1" in
    *.sh|*.py) return 0 ;;
    *) return 1 ;;
  esac
}

# 2. Install/update bundled theme and root plugin
if (( INSTALL_BG )); then
  mkdir -p "$THEME_DEST/backgrounds"
  for rel in "${THEME_FILES[@]}"; do
    backup_if_modified "$THEME_DEST/$rel" "$STAGE_DIR/theme/$rel" "theme/$rel"
    install_immutable_file "$STAGE_DIR/theme/$rel" "$THEME_DEST/$rel" 0444
  done

  SRC_REAL="$(realpath "$SRC_DIR")"
  PLUGIN_REAL="$(realpath -m "$PLUGIN_DEST")"
  if [[ "$SRC_REAL" != "$PLUGIN_REAL" ]]; then
    if [[ -d "$PLUGIN_DEST/.git" ]]; then
      echo "Detected git-managed plugin checkout at $PLUGIN_DEST; keeping git files intact (update it with: omarchy plugin update $PLUGIN_ID)."
    else
      mkdir -p "$PLUGIN_DEST"
      for rel in "${PLUGIN_FILES[@]}"; do
        mode=0444
        is_exec_rel "$rel" && mode=0555
        backup_if_modified "$PLUGIN_DEST/$rel" "$STAGE_DIR/plugin/$rel" "plugin/$rel"
        install_immutable_file "$STAGE_DIR/plugin/$rel" "$PLUGIN_DEST/$rel" "$mode"
      done
    fi
  fi
fi

# 3. Install/update LockScreen companion plugin
if (( INSTALL_LOCK )); then
  if [[ -d "$LOCK_PLUGIN_DEST/.git" ]]; then
    echo "Detected git-managed checkout at $LOCK_PLUGIN_DEST; keeping git files intact."
  else
    mkdir -p "$LOCK_PLUGIN_DEST"
    for rel in "${LOCK_PLUGIN_FILES[@]}"; do
      mode=0444
      is_exec_rel "$rel" && mode=0555
      backup_if_modified "$LOCK_PLUGIN_DEST/$rel" "$STAGE_DIR/lockscreen/$rel" "lockscreen/$rel"
      install_immutable_file "$STAGE_DIR/lockscreen/$rel" "$LOCK_PLUGIN_DEST/$rel" "$mode"
    done
  fi
fi

# 4. Install/update Lukspage companion plugin
if (( INSTALL_LUKS )); then
  if [[ -d "$LUKS_PLUGIN_DEST/.git" ]]; then
    echo "Detected git-managed checkout at $LUKS_PLUGIN_DEST; keeping git files intact."
  else
    mkdir -p "$LUKS_PLUGIN_DEST"
    for rel in "${LUKS_PLUGIN_FILES[@]}"; do
      mode=0444
      is_exec_rel "$rel" && mode=0555
      backup_if_modified "$LUKS_PLUGIN_DEST/$rel" "$STAGE_DIR/lukspage/$rel" "lukspage/$rel"
      install_immutable_file "$STAGE_DIR/lukspage/$rel" "$LUKS_PLUGIN_DEST/$rel" "$mode"
    done
  fi
fi

# 5. Record bundled file checksums so uninstall.sh can detect local edits.
mkdir -p "$STATE_DIR"
{
  if (( INSTALL_BG )); then
    for rel in "${THEME_FILES[@]}"; do
      [[ -f "$THEME_DEST/$rel" ]] && printf '%s  %s\n' "$(sha256sum "$THEME_DEST/$rel" | awk '{print $1}')" "$THEME_DEST/$rel"
    done
    if [[ ! -d "$PLUGIN_DEST/.git" ]]; then
      for rel in "${PLUGIN_FILES[@]}"; do
        [[ -f "$PLUGIN_DEST/$rel" ]] && printf '%s  %s\n' "$(sha256sum "$PLUGIN_DEST/$rel" | awk '{print $1}')" "$PLUGIN_DEST/$rel"
      done
    fi
  fi
  if (( INSTALL_LOCK )) && [[ ! -d "$LOCK_PLUGIN_DEST/.git" ]]; then
    for rel in "${LOCK_PLUGIN_FILES[@]}"; do
      [[ -f "$LOCK_PLUGIN_DEST/$rel" ]] && printf '%s  %s\n' "$(sha256sum "$LOCK_PLUGIN_DEST/$rel" | awk '{print $1}')" "$LOCK_PLUGIN_DEST/$rel"
    done
  fi
  if (( INSTALL_LUKS )) && [[ ! -d "$LUKS_PLUGIN_DEST/.git" ]]; then
    for rel in "${LUKS_PLUGIN_FILES[@]}"; do
      [[ -f "$LUKS_PLUGIN_DEST/$rel" ]] && printf '%s  %s\n' "$(sha256sum "$LUKS_PLUGIN_DEST/$rel" | awk '{print $1}')" "$LUKS_PLUGIN_DEST/$rel"
    done
  fi
} >"$LEDGER_FILE.tmp"
mv -f "$LEDGER_FILE.tmp" "$LEDGER_FILE"

wait_for_plugin() {
  local target_id="$1"
  for (( attempt = 0; attempt < 40; attempt++ )); do
    if omarchy plugin list --json | jq -e --arg id "$target_id" 'any(.[]; .id == $id)' >/dev/null; then
      return 0
    fi
    sleep 0.05
  done
  return 1
}

if omarchy plugin list --json >/dev/null 2>&1; then
  if (( INSTALL_BG )); then
    while IFS= read -r other_id; do
      [[ -n "$other_id" && "$other_id" != "$PLUGIN_ID" ]] || continue
      omarchy plugin disable "$other_id"
    done < <(omarchy plugin list --json | jq -r '.[] | select(.enabled and (.id == "omarchy.background" or .clonedFrom == "omarchy.background")) | .id')
  fi

  if (( INSTALL_LOCK )); then
    while IFS= read -r other_id; do
      [[ -n "$other_id" && "$other_id" != "$LOCK_PLUGIN_ID" ]] || continue
      omarchy plugin disable "$other_id"
    done < <(omarchy plugin list --json | jq -r '.[] | select(.enabled and (.id == "omarchy.lock" or .clonedFrom == "omarchy.lock")) | .id')
  fi

  omarchy-shell shell rescanPlugins >/dev/null

  if (( INSTALL_BG )); then
    wait_for_plugin "$PLUGIN_ID" || true
    if ! omarchy plugin list --json | jq -e --arg id "$PLUGIN_ID" 'any(.[]; .id == $id and .enabled)' >/dev/null; then
      omarchy plugin enable "$PLUGIN_ID"
    fi
  fi

  if (( INSTALL_LOCK )); then
    wait_for_plugin "$LOCK_PLUGIN_ID" || true
    if ! omarchy plugin list --json | jq -e --arg id "$LOCK_PLUGIN_ID" 'any(.[]; .id == $id and .enabled)' >/dev/null; then
      omarchy plugin enable "$LOCK_PLUGIN_ID"
    fi
  fi

  if (( INSTALL_LUKS )); then
    wait_for_plugin "$LUKS_PLUGIN_ID" || true
    if ! omarchy plugin list --json | jq -e --arg id "$LUKS_PLUGIN_ID" 'any(.[]; .id == $id and .enabled)' >/dev/null; then
      omarchy plugin enable "$LUKS_PLUGIN_ID"
    fi
  fi

  if [[ "$(omarchy-shell lock isLocked 2>/dev/null || echo false)" != "true" ]]; then
    omarchy restart shell
  fi

  if (( INSTALL_BG )); then
    omarchy theme set "$THEME_SLUG"
    omarchy theme bg set "$THEME_DEST/backgrounds/1-omx-base-pixelfield.png"
  fi
else
  echo "Note: omarchy-shell is not running; files staged. Enable in session with:"
  (( INSTALL_BG )) && echo "  omarchy plugin enable $PLUGIN_ID && omarchy theme set $THEME_SLUG"
  (( INSTALL_LOCK )) && echo "  omarchy plugin enable $LOCK_PLUGIN_ID"
  (( INSTALL_LUKS )) && echo "  omarchy plugin enable $LUKS_PLUGIN_ID"
fi

if (( BACKUP_USED )); then
  echo "Backed up modified files to $BACKUP_DIR"
fi
echo "Installed OMX-Base Suite (bg=$INSTALL_BG, lock=$INSTALL_LOCK, luks=$INSTALL_LUKS)"
if (( INSTALL_LUKS )) && [[ ! -f /etc/initcpio/install/omx-lukspage ]]; then
  echo "LUKS preview is ready now (omarchy-shell lukspage preview). To activate at early boot, see plugins/omx-lukspage/README.md for verified root staging."
fi
echo "Open the OMX-Base Studio from the bar icon, middle-click desktop, or: omarchy-shell shell summon $PLUGIN_ID"
