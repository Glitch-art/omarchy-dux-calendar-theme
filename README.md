# omarchy-dux-calendar-theme

Dux Calendar (`dcal`) follows your **Omarchy** theme live. A `theme-set` hook regenerates dcal's custom theme file from the active Omarchy `colors.toml` on every `omarchy theme set` — dcal watches that file and repaints instantly, no restart needed.

> Tested with Dux Calendar v2.1.2 on Omarchy 4 (dark: tokyo-night, light: whitegold).

The binary is still `dcal` and the config directory is still
`~/.config/dankcal`, both unchanged upstream, so nothing moves on your disk.

## Preview

| Light | Dark |
|---|---|
| ![Dux Calendar with a light Omarchy theme](assets/screenshots/dux-calendar-light.png) | ![Dux Calendar with a dark Omarchy theme](assets/screenshots/dux-calendar-dark.png) |

## Requirements

- [Omarchy](https://omarchy.org/) 4 (Quattro; pre-Quattro paths also supported)
- [Dux Calendar](https://github.com/duxlabs-dev/dux-calendar) (`dcal`, e.g. the `dux-calendar-bin` AUR package)
- `jq`

## Install

### Install with `omarchy hook install` (recommended)

The native Omarchy way — transparent, one hook, nothing else:

```bash
git clone https://github.com/Glitch-art/omarchy-dux-calendar-theme.git
cd omarchy-dux-calendar-theme
omarchy hook install theme-set theme-set.d/40-dux-calendar.sh
```

Then do the one-time pointer step (tells dcal where to look — once, never again).
Either re-run the hook once via install (see below), or edit
`~/.config/dankcal/ui-settings.json` by hand:

```json
{
    "colorSource": "custom",
    "customThemeFile": "~/.config/dankcal/omarchy-theme.json"
}
```

Finally generate the theme file for the current theme:

```bash
~/.config/omarchy/hooks/theme-set.d/40-dux-calendar.sh "$(cat ~/.local/state/omarchy/current/theme.name)"
```

### Automatic installer (alternative)

Does the above for you (hook + pointer with backup + first generation), idempotently:

```bash
git clone https://github.com/Glitch-art/omarchy-dux-calendar-theme.git
cd omarchy-dux-calendar-theme
./install.sh
```

To remove everything it added: `./uninstall.sh` (keeps the pointer;
`./uninstall.sh --revert-pointer` also restores `colorSource=auto`).

## How it works

1. `omarchy theme set <name>` fires the `theme-set` hook with the theme slug in `$1`.
2. `40-dux-calendar.sh` resolves the active palette (`colors.toml`, Quattro path first,
   legacy second) and writes `~/.config/dankcal/omarchy-theme.json` as
   `{dark, light}` (same palette in both, so portal light/dark mismatches can't
   desync it). Writes are atomic (tmp + move).
3. dcal's `FileView` watches that file (`watchChanges`) and repaints live.
   `themeMode` stays `auto`: Omarchy already flips the portal light/dark hint
   via `gsettings`, which dcal follows.

The hook never touches `ui-settings.json`, your accounts, or your calendar
database. It refuses to write when the palette resolves empty instead of
emitting defaults. If `dcal`/`jq` are missing it skips quietly.

## Color mapping (Omarchy → dcal)

| dcal | Omarchy |
|---|---|
| `primary`, `surfaceTint` | `accent` (falls back to `color4`) |
| `primaryText` | `background` |
| `primaryContainer` | `selection` |
| `secondary` | `color5` |
| `surface`, `background` | `background` |
| `surfaceText`, `backgroundText` | `foreground` |
| `surfaceVariant` | `selection_background` |
| `surfaceVariantText`, `outline` | `muted` (falls back to `color8`) |
| `surfaceContainer` / `High` / `Highest` | `background` mixed 6/10/15% toward `foreground` (Omarchy `mix` logic, correct elevation direction on light and dark themes) |
| `error` / `warning` / `info` / `success` | `red` / `yellow` / `blue` / `green` |

Missing keys fall back to dcal's active preset (custom themes merge over it),
so a partial palette degrades gracefully instead of breaking.

## Compatibility

Also works as a drop-in hooklette for
[imbypass/omarchy-theme-hook](https://github.com/imbypass/omarchy-theme-hook):
it consumes that runner's exported color vars when present (`$primary_background`,
`$normal_blue`, …) and self-resolves from `colors.toml` otherwise. Executable
bit = enabled, per that project's convention (note: stock `omarchy-hook` runs
every `*.sh` regardless; to disable there, rename to a non-`.sh` suffix).

## Privacy

This hook reads only your Omarchy palette and writes only the theme JSON.
It never reads your events, accounts, or credentials. Do not commit your
`~/.config/dankcal/` directory (database, settings) anywhere — only the files
in this repo are meant to be shared.

## License

MIT — see [LICENSE](LICENSE).
