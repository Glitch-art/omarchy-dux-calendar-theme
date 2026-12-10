#!/bin/bash
# 40-dux-calendar.sh — sync the active Omarchy palette to Dux Calendar (dcal).
#
# Runs on every `omarchy theme set` with the theme slug in $1.
# Writes ~/.config/dankcal/omarchy-theme.json ({dark, light}); dcal watches
# that file and repaints live — no restart needed.
# One-time setup (done once by hand, never by this script): point dcal at
# the file with colorSource=custom + customThemeFile in ui-settings.json.

# Helpers when running under stock omarchy-hook (their runner provides these).
declare -F success >/dev/null || success() { echo -e "\e[32m[SUCCESS]\e[0m $1"; }
declare -F skipped >/dev/null || skipped() { echo -e "\033[0;34m[SKIPPED]\e[0m $1 not found. Skipping.."; exit 0; }
declare -F error >/dev/null || error() { echo -e "\e[31m[ERROR]\e[0m $1" >&2; exit 1; }

command -v dcal >/dev/null 2>&1 || skipped "Dux Calendar"
command -v jq >/dev/null 2>&1 || skipped "jq"

THEME_SLUG="${1:-unknown}"
DCAL_THEME_FILE="$HOME/.config/dankcal/omarchy-theme.json"

# Colors arrive exported by the theme-hook runner, or are resolved here
# (Quattro path first, legacy second) so it also works standalone.
if [[ -z ${primary_background:-} || -z ${primary_foreground:-} ]]; then
  COLORS=""
  for c in "$HOME/.local/state/omarchy/current/theme/colors.toml" \
           "$HOME/.config/omarchy/current/theme/colors.toml"; do
    if [[ -f $c ]]; then COLORS=$c; break; fi
  done
  [[ -n $COLORS ]] || error "colors.toml not found (Omarchy theme?)"
  extract_color() {
    awk -v color="$1" '$1 == color && /=/ {
      if (match($0, /#([0-9a-fA-F]{6})/)) { print substr($0, RSTART+1, 6); exit } }' "$COLORS"
  }
  # pick A B: theme value under its semantic name first, then its colorN
  # alias. Not every colors.toml spells both (e.g. tokyo-night has red but
  # no literal color1; whitegold has both).
  pick() {
    local v
    v=$(extract_color "$1")
    [[ -n $v ]] || v=$(extract_color "$2")
    printf '%s' "$v"
  }
  primary_foreground=$(extract_color foreground)
  primary_background=$(extract_color background)
  accent=$(pick accent color4)
  muted=$(pick muted color8)
  selection_background=$(extract_color selection_background)
  normal_red=$(pick red color1)
  normal_green=$(pick green color2)
  normal_yellow=$(pick yellow color3)
  normal_blue=$(pick blue color4)
  normal_magenta=$(pick magenta color5)
  bright_black=$(extract_color color8)
fi

[[ -n ${primary_background:-} && -n ${primary_foreground:-} ]] \
  || error "empty palette from colors.toml; refusing to write defaults"

# Accent/muted have no runner export; prefer the theme's own values.
accent=${accent:-${normal_blue:-}}
muted=${muted:-${bright_black:-}}
selection_background=${selection_background:-$(extract_color selection)}
selection_background=${selection_background:-${muted:-${normal_blue:-}}}
[[ -n $accent && -n $muted ]] || error "could not resolve accent/muted"

# mix $1 $2 $3: lerp two bare-hex colors $3 percent toward $2 (Omarchy `mix`).
mix() {
  local r=$(( (16#${1:0:2}*(100-$3) + 16#${2:0:2}*$3 + 50)/100 ))
  local g=$(( (16#${1:2:2}*(100-$3) + 16#${2:2:2}*$3 + 50)/100 ))
  local b=$(( (16#${1:4:2}*(100-$3) + 16#${2:4:2}*$3 + 50)/100 ))
  printf '%02x%02x%02x' "$r" "$g" "$b"
}

container=$(mix "$primary_background" "$primary_foreground" 6)
container_high=$(mix "$primary_background" "$primary_foreground" 10)
container_highest=$(mix "$primary_background" "$primary_foreground" 15)

mkdir -p "$(dirname "$DCAL_THEME_FILE")"
tmp="$DCAL_THEME_FILE.tmp.$$"
jq -n \
  --arg name "Omarchy $THEME_SLUG" \
  --arg primary "#$accent" \
  --arg primaryText "#$primary_background" \
  --arg primaryContainer "#$selection_background" \
  --arg secondary "#$normal_magenta" \
  --arg surface "#$primary_background" \
  --arg surfaceText "#$primary_foreground" \
  --arg surfaceVariant "#$selection_background" \
  --arg surfaceVariantText "#$muted" \
  --arg surfaceTint "#$accent" \
  --arg background "#$primary_background" \
  --arg backgroundText "#$primary_foreground" \
  --arg outline "#$muted" \
  --arg surfaceContainer "#$container" \
  --arg surfaceContainerHigh "#$container_high" \
  --arg surfaceContainerHighest "#$container_highest" \
  --arg error "#$normal_red" \
  --arg warning "#$normal_yellow" \
  --arg info "#$normal_blue" \
  --arg success_ "#$normal_green" \
  '$ARGS.named | .success = .success_ | del(.success_) | {dark: ., light: .}' > "$tmp" \
  && mv "$tmp" "$DCAL_THEME_FILE" \
  || error "could not write $DCAL_THEME_FILE"

success "Dux Calendar theme updated (Omarchy $THEME_SLUG)!"
exit 0
