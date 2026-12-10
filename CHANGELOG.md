# Changelog

## 1.0.0 — 2026-12-10

* Renamed the project to `omarchy-dux-calendar-theme` after upstream
  DankCalendar became Dux Calendar (`duxlabs-dev/dux-calendar`).
* Hook renamed to `40-dux-calendar.sh`; `install.sh` removes the legacy
  `40-dankcal.sh` only when it is this project's hook.
* Tested with Dux Calendar 2.1.2. The binary (`dcal`) and the config directory
  (`~/.config/dankcal`) are unchanged upstream, so existing setups keep working.
* Screenshots renamed under `assets/screenshots/`.
