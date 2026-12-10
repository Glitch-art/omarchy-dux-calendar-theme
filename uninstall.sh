#!/bin/bash
# uninstall.sh — remove what install.sh added. Nothing else.
#
# Never touches your calendars, accounts, events, or the dcal database.
# The ui-settings.json pointer is left in place by default (harmless without
# the theme file: dcal falls back to its preset); pass --revert-pointer to
# restore colorSource=auto (with a backup first).
# Usage: ./uninstall.sh [--revert-pointer]

set -e

HOOK_DST="$HOME/.config/omarchy/hooks/theme-set.d/40-dux-calendar.sh"
LEGACY_HOOK="$HOME/.config/omarchy/hooks/theme-set.d/40-dankcal.sh"
DCAL_THEME_FILE="$HOME/.config/dankcal/omarchy-theme.json"
DCAL_SETTINGS="$HOME/.config/dankcal/ui-settings.json"

rm -f "$HOOK_DST" "$LEGACY_HOOK" "$DCAL_THEME_FILE"
echo "removed hook and generated theme file"

if [[ ${1:-} == "--revert-pointer" ]]; then
  if [[ -f $DCAL_SETTINGS ]]; then
    backup="$DCAL_SETTINGS.bak.$(date +%s)"
    cp "$DCAL_SETTINGS" "$backup"
    echo "backup: $backup"
    tmp="$DCAL_SETTINGS.tmp.$$"
    jq '.colorSource = "auto" | .customThemeFile = ""' "$DCAL_SETTINGS" > "$tmp" \
      && mv "$tmp" "$DCAL_SETTINGS"
    echo "pointer reverted to colorSource=auto"
  else
    echo "note: $DCAL_SETTINGS not found, nothing to revert"
  fi
else
  echo "pointer left as-is (dcal falls back to its preset theme)."
  echo "to also revert it: ./uninstall.sh --revert-pointer"
fi
