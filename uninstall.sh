#!/bin/bash
set -euo pipefail

THEME_SLUG="omx-base"
THEME_DEST="$HOME/.config/omarchy/themes/$THEME_SLUG"
PLUGIN_ID="linuxfruitsaladai.omx-base-bg"
PLUGIN_DEST="$HOME/.config/omarchy/plugins/$PLUGIN_ID"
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
      echo "Removes bundled OMX-Base-theme files (backing up modified files and preserving user-added files) and restores omarchy.background."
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
  read -r -p "Remove bundled $PLUGIN_ID and $THEME_SLUG files and restore omarchy.background? [y/N] " reply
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

PLUGIN_FILES=(
  "manifest.json"
  "Background.qml"
  "DesktopPixelField.qml"
  "PixelFieldModel.js"
  "BarWidget.qml"
  "Panel.qml"
  "render_wallpaper.py"
  "i18n/en.json"
  "${BACKGROUND_FILES[@]}"
  "install.sh"
  "uninstall.sh"
  "LICENSE"
  "README.md"
)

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

SHELL_RUNNING=0
if omarchy plugin list --json >/dev/null 2>&1; then
  SHELL_RUNNING=1
  if omarchy plugin list --json 2>/dev/null | jq -e --arg id "$PLUGIN_ID" 'any(.[]; .id == $id and .enabled)' >/dev/null; then
    omarchy plugin disable "$PLUGIN_ID" || true
  fi
  omarchy plugin enable omarchy.background >/dev/null 2>&1 || true
fi

# Remove ONLY bundled theme files; preserve any user-added files.
for rel in "${THEME_FILES[@]}"; do
  remove_bundled_file "$THEME_DEST/$rel" "theme/$rel"
done

has_dirty_git_checkout() {
  local repo="$1" status_out
  if ! status_out="$(git -C "$repo" status --porcelain --untracked-files=all 2>/dev/null)"; then
    return 0
  fi
  [[ -n "$status_out" ]]
}

if [[ -d "$PLUGIN_DEST/.git" ]]; then
  if (( SHELL_RUNNING )); then
    if has_dirty_git_checkout "$PLUGIN_DEST"; then
      if mkdir -p "$BACKUP_DIR" && cp -a "$PLUGIN_DEST" "$BACKUP_DIR/plugin"; then
        BACKUP_USED=1
      else
        echo "Warning: failed to back up modified checkout at $PLUGIN_DEST; preserving checkout." >&2
        REMOVE_FAILED=1
      fi
    fi
    if (( ! REMOVE_FAILED )) && ! omarchy plugin remove "$PLUGIN_ID" --yes >/dev/null 2>&1; then
      echo "Warning: omarchy plugin remove failed for $PLUGIN_ID; preserved checkout at $PLUGIN_DEST." >&2
      REMOVE_FAILED=1
    fi
  else
    if mkdir -p "$BACKUP_DIR" && mv "$PLUGIN_DEST" "$BACKUP_DIR/plugin"; then
      BACKUP_USED=1
    else
      echo "Warning: failed to move checkout at $PLUGIN_DEST to backup; preserving checkout." >&2
      REMOVE_FAILED=1
    fi
  fi
else
  for rel in "${PLUGIN_FILES[@]}"; do
    remove_bundled_file "$PLUGIN_DEST/$rel" "plugin/$rel"
  done
  rmdir "$PLUGIN_DEST/backgrounds" 2>/dev/null || true
  rmdir "$PLUGIN_DEST/i18n" 2>/dev/null || true
  rmdir "$PLUGIN_DEST" 2>/dev/null || true
fi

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
  echo "Backed up locally modified files or git checkout to $BACKUP_DIR"
fi
if [[ -d "$THEME_DEST" || -d "$PLUGIN_DEST" ]]; then
  echo "Preserved remaining directory(ies):"
  [[ -d "$THEME_DEST" ]] && echo "  - $THEME_DEST"
  [[ -d "$PLUGIN_DEST" ]] && echo "  - $PLUGIN_DEST"
fi
if (( REMOVE_FAILED )); then
  echo "Uninstall completed with warnings; review preserved checkout above." >&2
  exit 1
fi
echo "Removed bundled $PLUGIN_ID and $THEME_SLUG files, restored omarchy.background"
