#!/bin/bash
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_SLUG="omx-base"
THEME_DEST="$HOME/.config/omarchy/themes/$THEME_SLUG"
PLUGIN_ID="linuxfruitsaladai.omx-base-bg"
PLUGIN_DEST="$HOME/.config/omarchy/plugins/$PLUGIN_ID"
STATE_DIR="$HOME/.local/state/omarchy"
LEDGER_FILE="$STATE_DIR/omx-base-installed.sha256"
BACKUP_ROOT="$STATE_DIR/backups"
TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$BACKUP_ROOT/omx-base-$TIMESTAMP"
BACKUP_USED=0

THEME_FILES=(
  "colors.toml"
  "backgrounds/1-omx-base-pixelfield.png"
  "backgrounds/2-omx-base-clean.png"
  "preview.png"
)

PLUGIN_FILES=(
  "manifest.json"
  "Background.qml"
  "DesktopPixelField.qml"
  "PixelFieldModel.js"
  "install.sh"
  "uninstall.sh"
  "LICENSE"
  "README.md"
)

STAGE_DIR="$(mktemp -d)"
trap 'rm -rf "$STAGE_DIR"' EXIT

# 1. Stage bundled files and validate BEFORE modifying any user directory.
mkdir -p "$STAGE_DIR/theme/backgrounds" "$STAGE_DIR/plugin"
for rel in "${THEME_FILES[@]}"; do
  src="$SRC_DIR/$rel"
  [[ -f "$src" && ! -L "$src" ]] || { echo "Missing or invalid bundled theme file: $rel" >&2; exit 1; }
  cp "$src" "$STAGE_DIR/theme/$rel"
done

for rel in "${PLUGIN_FILES[@]}"; do
  src="$SRC_DIR/$rel"
  [[ -f "$src" && ! -L "$src" ]] || { echo "Missing or invalid bundled plugin file: $rel" >&2; exit 1; }
  cp "$src" "$STAGE_DIR/plugin/$rel"
done

omarchy plugin validate "$STAGE_DIR/plugin"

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

# 2. Install/update ONLY bundled theme files as immutable (read-only),
#    backing up modified bundled files and preserving all user-added files.
mkdir -p "$THEME_DEST/backgrounds"
for rel in "${THEME_FILES[@]}"; do
  backup_if_modified "$THEME_DEST/$rel" "$STAGE_DIR/theme/$rel" "theme/$rel"
  install_immutable_file "$STAGE_DIR/theme/$rel" "$THEME_DEST/$rel" 0444
done

# 3. Install/update ONLY bundled plugin files (unless running inside a git-managed
#    omarchy plugin add checkout at $PLUGIN_DEST).
SRC_REAL="$(realpath "$SRC_DIR")"
PLUGIN_REAL="$(realpath -m "$PLUGIN_DEST")"
if [[ "$SRC_REAL" != "$PLUGIN_REAL" ]]; then
  mkdir -p "$PLUGIN_DEST"
  for rel in "${PLUGIN_FILES[@]}"; do
    mode=0444
    [[ "$rel" == "install.sh" || "$rel" == "uninstall.sh" ]] && mode=0555
    backup_if_modified "$PLUGIN_DEST/$rel" "$STAGE_DIR/plugin/$rel" "plugin/$rel"
    install_immutable_file "$STAGE_DIR/plugin/$rel" "$PLUGIN_DEST/$rel" "$mode"
  done
fi

# 4. Record bundled file checksums so uninstall.sh can detect local edits.
mkdir -p "$STATE_DIR"
{
  for rel in "${THEME_FILES[@]}"; do
    printf '%s  %s\n' "$(sha256sum "$THEME_DEST/$rel" | awk '{print $1}')" "$THEME_DEST/$rel"
  done
  for rel in "${PLUGIN_FILES[@]}"; do
    if [[ -f "$PLUGIN_DEST/$rel" ]]; then
      printf '%s  %s\n' "$(sha256sum "$PLUGIN_DEST/$rel" | awk '{print $1}')" "$PLUGIN_DEST/$rel"
    fi
  done
} >"$LEDGER_FILE.tmp"
mv -f "$LEDGER_FILE.tmp" "$LEDGER_FILE"

while IFS= read -r other_id; do
  [[ -n "$other_id" && "$other_id" != "$PLUGIN_ID" ]] || continue
  omarchy plugin disable "$other_id"
done < <(omarchy plugin list --json | jq -r '.[] | select(.enabled and (.id == "omarchy.background" or .clonedFrom == "omarchy.background")) | .id')

omarchy-shell shell rescanPlugins >/dev/null
for (( attempt = 0; attempt < 40; attempt++ )); do
  if omarchy plugin list --json | jq -e --arg id "$PLUGIN_ID" 'any(.[]; .id == $id)' >/dev/null; then
    break
  fi
  sleep 0.05
done

omarchy plugin enable "$PLUGIN_ID" >/dev/null 2>&1 || true

if [[ "$(omarchy-shell lock isLocked 2>/dev/null || echo false)" != "true" ]]; then
  omarchy restart shell
fi

omarchy theme set "$THEME_SLUG"
omarchy theme bg set "$THEME_DEST/backgrounds/1-omx-base-pixelfield.png"

if (( BACKUP_USED )); then
  echo "Backed up modified files to $BACKUP_DIR"
fi
echo "Installed immutable theme '$THEME_SLUG' at $THEME_DEST and enabled '$PLUGIN_ID' at $PLUGIN_DEST"
echo "Note: Bundled theme files are read-only. To customize, copy as a new theme: cp -r \"$THEME_DEST\" ~/.config/omarchy/themes/<new-name>"
