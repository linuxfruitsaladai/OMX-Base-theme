#!/bin/bash
set -euo pipefail

SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_SLUG="omx-base"
THEME_DEST="$HOME/.config/omarchy/themes/$THEME_SLUG"
PLUGIN_ID="linuxfruitsaladai.omx-base-bg"
PLUGIN_DEST="$HOME/.config/omarchy/plugins/$PLUGIN_ID"

mkdir -p "$THEME_DEST"
find "$THEME_DEST" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
cp -a "$SRC_DIR/colors.toml" "$THEME_DEST/colors.toml"
cp -a "$SRC_DIR/backgrounds" "$THEME_DEST/backgrounds"
[[ -f "$SRC_DIR/preview.png" ]] && cp -a "$SRC_DIR/preview.png" "$THEME_DEST/preview.png"

if [[ "$(realpath "$SRC_DIR")" != "$(realpath -m "$PLUGIN_DEST")" ]]; then
  mkdir -p "$PLUGIN_DEST"
  find "$PLUGIN_DEST" -mindepth 1 -maxdepth 1 -exec rm -rf {} +
  for f in manifest.json Background.qml DesktopPixelField.qml PixelFieldModel.js install.sh uninstall.sh LICENSE README.md; do
    [[ -e "$SRC_DIR/$f" ]] && cp -a "$SRC_DIR/$f" "$PLUGIN_DEST/$f"
  done
fi

omarchy plugin validate "$PLUGIN_DEST"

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

echo "Installed theme '$THEME_SLUG' at $THEME_DEST and enabled '$PLUGIN_ID' at $PLUGIN_DEST"
