#!/bin/bash
set -euo pipefail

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
BACKUP_DIR="$STATE_DIR/backups/omx-base-uninstall-$(date +%Y%m%d-%H%M%S)"
ASSUME_YES=0
BACKUP_USED=0
REMOVE_FAILED=0

while (( $# > 0 )); do
  case "$1" in
    -y|--yes)
      ASSUME_YES=1
      shift
      ;;
    -h|--help)
      echo "Usage: ./uninstall.sh [--yes]"
      echo "Removes bundled OMX-Base-theme suite files (backing up modified files and preserving user-added files) and restores omarchy.background & omarchy.lock."
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

if (( ! ASSUME_YES )); then
  if [[ ! -t 0 ]]; then
    echo "Refusing non-interactive uninstall without --yes." >&2
    exit 1
  fi
  read -r -p "Remove bundled OMX-Base suite ($PLUGIN_ID, $LOCK_PLUGIN_ID, $LUKS_PLUGIN_ID, $THEME_SLUG) and restore omarchy defaults? [y/N] " reply
  case "${reply,,}" in
    y|yes) ;;
    *)
      echo "Aborted."
      exit 1
      ;;
  esac
fi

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

recorded_sha_for() {
  local target="$1" line sha path
  [[ -f "$LEDGER_FILE" ]] || return 1
  while IFS= read -r line; do
    sha="${line%%  *}"
    path="${line#*  }"
    if [[ "$path" == "$target" ]]; then
      printf '%s\n' "$sha"
      return 0
    fi
  done <"$LEDGER_FILE"
  return 1
}

remove_bundled_file() {
  local target="$1"
  local label="$2"
  local expected_sha current_sha

  [[ -f "$target" ]] || return 0
  expected_sha="$(recorded_sha_for "$target" || true)"
  current_sha="$(sha256sum "$target" | awk '{print $1}')"

  # Back up if no ledger exists or if the user modified the bundled file.
  if [[ -z "$expected_sha" || "$current_sha" != "$expected_sha" ]]; then
    mkdir -p "$(dirname "$BACKUP_DIR/$label")"
    cp -a "$target" "$BACKUP_DIR/$label"
    BACKUP_USED=1
  fi

  rm -f "$target"
}

remove_plugin_dir() {
  local pid="$1"
  local pdest="$2"
  local label="$3"
  shift 3
  local -a files=("$@")

  [[ -e "$pdest" ]] || return 0
  if [[ -d "$pdest/.git" ]]; then
    if (( SHELL_RUNNING )); then
      if mkdir -p "$BACKUP_DIR" && cp -a "$pdest" "$BACKUP_DIR/$label"; then
        BACKUP_USED=1
        if ! omarchy plugin remove "$pid" --yes >/dev/null 2>&1; then
          echo "Warning: omarchy plugin remove failed for $pid; preserved checkout at $pdest." >&2
          REMOVE_FAILED=1
        fi
      else
        echo "Warning: failed to back up git checkout at $pdest; preserving checkout." >&2
        REMOVE_FAILED=1
      fi
    else
      if mkdir -p "$BACKUP_DIR" && mv "$pdest" "$BACKUP_DIR/$label"; then
        BACKUP_USED=1
      else
        echo "Warning: failed to move checkout at $pdest to backup; preserving checkout." >&2
        REMOVE_FAILED=1
      fi
    fi
  else
    for rel in "${files[@]}"; do
      remove_bundled_file "$pdest/$rel" "$label/$rel"
    done
    find "$pdest" -depth -type d -empty -delete 2>/dev/null || true
  fi
}

SHELL_RUNNING=0
if omarchy plugin list --json >/dev/null 2>&1; then
  SHELL_RUNNING=1
  for pid in "$PLUGIN_ID" "$LOCK_PLUGIN_ID" "$LUKS_PLUGIN_ID"; do
    if omarchy plugin list --json 2>/dev/null | jq -e --arg id "$pid" 'any(.[]; .id == $id and .enabled)' >/dev/null; then
      omarchy plugin disable "$pid" || true
    fi
  done
  omarchy plugin enable omarchy.background >/dev/null 2>&1 || true
  omarchy plugin enable omarchy.lock >/dev/null 2>&1 || true
fi

# Remove ONLY bundled theme files; preserve any user-added files.
for rel in "${THEME_FILES[@]}"; do
  remove_bundled_file "$THEME_DEST/$rel" "theme/$rel"
done

remove_plugin_dir "$PLUGIN_ID" "$PLUGIN_DEST" "plugin" "${PLUGIN_FILES[@]}"
remove_plugin_dir "$LOCK_PLUGIN_ID" "$LOCK_PLUGIN_DEST" "lockscreen" "${LOCK_PLUGIN_FILES[@]}"
remove_plugin_dir "$LUKS_PLUGIN_ID" "$LUKS_PLUGIN_DEST" "lukspage" "${LUKS_PLUGIN_FILES[@]}"

rmdir "$THEME_DEST/backgrounds" 2>/dev/null || true
rmdir "$THEME_DEST" 2>/dev/null || true
rm -f "$LEDGER_FILE"

if (( SHELL_RUNNING )); then
  omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true
  if [[ "$(omarchy-shell lock isLocked 2>/dev/null || echo false)" != "true" ]]; then
    omarchy restart shell >/dev/null 2>&1 || true
  fi
fi

if (( BACKUP_USED )); then
  echo "Backed up locally modified files or git checkouts to $BACKUP_DIR"
fi
for d in "$THEME_DEST" "$PLUGIN_DEST" "$LOCK_PLUGIN_DEST" "$LUKS_PLUGIN_DEST"; do
  if [[ -d "$d" ]]; then
    echo "Preserved remaining directory: $d"
  fi
done
if (( REMOVE_FAILED )); then
  echo "Uninstall completed with warnings; review preserved checkout above." >&2
  exit 1
fi
echo "Removed bundled OMX-Base suite files and restored omarchy.background & omarchy.lock"
