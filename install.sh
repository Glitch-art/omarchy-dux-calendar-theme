#!/bin/bash
# install.sh — install the Dux Calendar (dcal) theme hook for Omarchy.
#
# Additive: installs theme-set.d/40-dux-calendar.sh and removes the
# pre-rename 40-dankcal.sh only when it is this project's hook. It never
# touches other hooks, never needs sudo, and makes no network calls.
# Usage: ./install.sh   (run from this repo)

set -e

SRC_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
HOOK_SRC="$SRC_DIR/theme-set.d/40-dux-calendar.sh"
HOOKS_DIR="$HOME/.config/omarchy/hooks/theme-set.d"
HOOK_DST="$HOOKS_DIR/40-dux-calendar.sh"
LEGACY_HOOK="$HOOKS_DIR/40-dankcal.sh"
DCAL_SETTINGS="$HOME/.config/dankcal/ui-settings.json"
DCAL_THEME_FILE="$HOME/.config/dankcal/omarchy-theme.json"
POINTER_FILE="~/.config/dankcal/omarchy-theme.json"

[[ -f $HOOK_SRC ]] || { echo "error: $HOOK_SRC not found" >&2; exit 1; }
command -v dcal >/dev/null 2>&1 || {
  echo "error: dcal is not installed (try the dux-calendar-bin AUR package)" >&2
  exit 1
}
command -v jq >/dev/null 2>&1 || { echo "error: jq is required" >&2; exit 1; }

mkdir -p "$HOOKS_DIR"
cp "$HOOK_SRC" "$HOOK_DST"
chmod +x "$HOOK_DST"
echo "installed hook: $HOOK_DST"

# Migrate from the pre-rename filename, but only if it is this project's hook.
if [[ -f $LEGACY_HOOK ]]; then
  if grep -q 'sync the active Omarchy palette to DankCalendar' "$LEGACY_HOOK"; then
    rm -f "$LEGACY_HOOK"
    echo "removed legacy hook: $LEGACY_HOOK"
  else
    echo "warning: $LEGACY_HOOK exists but is not this project's hook; left untouched" >&2
  fi
fi

# One-time pointer: tell dcal to use the generated file. Only when missing,
# always with a backup, never again afterwards (the hook itself never
# touches this file).
if [[ ! -f $DCAL_SETTINGS ]]; then
  echo "note: $DCAL_SETTINGS does not exist yet — launch dcal once, then re-run ./install.sh"
  echo "      (or set colorSource=custom and customThemeFile=$POINTER_FILE by hand)"
elif [[ $(jq -r '.colorSource' "$DCAL_SETTINGS") == "custom" && \
        $(jq -r '.customThemeFile' "$DCAL_SETTINGS") == "$POINTER_FILE" ]]; then
  echo "pointer already set in ui-settings.json (nothing to do)"
else
  backup="$DCAL_SETTINGS.bak.$(date +%s)"
  cp "$DCAL_SETTINGS" "$backup"
  echo "backup: $backup"
  tmp="$DCAL_SETTINGS.tmp.$$"
  jq '.colorSource = "custom" | .customThemeFile = "~/.config/dankcal/omarchy-theme.json"' \
    "$DCAL_SETTINGS" > "$tmp" && mv "$tmp" "$DCAL_SETTINGS"
  echo "pointer set: colorSource=custom customThemeFile=$POINTER_FILE"
fi

# Generate the theme file right now from the active Omarchy theme.
slug="$(cat "$HOME/.local/state/omarchy/current/theme.name" 2>/dev/null || echo manual)"
bash "$HOOK_DST" "$slug"

echo "done. Change Omarchy themes and dcal will follow live (no restart needed)."
echo "revert anytime with ./uninstall.sh"
