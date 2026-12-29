# Cmd+Ctrl+I opens Zen Browser instead of Firefox

Status: done (2026-12-29, made by choice on request: a rebound key)

- `zen-browser-bin` 1.28b from the `omarchy` repo. Command `zen-browser`,
  window class `zen`.
- `hypr/mac-cmd-ctrl.lua`: the `I` row is Zen.
- `hypr/mac-app-keys.lua`: Zen counts as a browser, and gets Firefox's private
  window key (Ctrl+Shift+P).

Drawback: Firefox has no key now.

Undo: revert the change, then `sudo pacman -Rs zen-browser-bin`.
