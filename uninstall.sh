#!/bin/bash
set -euo pipefail

THEME_SLUG="omx-base"
THEME_DEST="$HOME/.config/omarchy/themes/$THEME_SLUG"
PLUGIN_ID="linuxfruitsaladai.omx-base-bg"
PLUGIN_DEST="$HOME/.config/omarchy/plugins/$PLUGIN_ID"

if omarchy plugin list --json 2>/dev/null | jq -e --arg id "$PLUGIN_ID" 'any(.[]; .id == $id and .enabled)' >/dev/null; then
  omarchy plugin disable "$PLUGIN_ID"
fi

omarchy plugin enable omarchy.background || true
rm -rf "$PLUGIN_DEST" "$THEME_DEST"
omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true

if [[ "$(omarchy-shell lock isLocked 2>/dev/null || echo false)" != "true" ]]; then
  omarchy restart shell
fi

echo "Removed $PLUGIN_ID and $THEME_SLUG, restored omarchy.background"
