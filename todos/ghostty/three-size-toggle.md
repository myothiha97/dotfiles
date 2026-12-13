# Cmd+Shift+Y cycles three sizes

Request (2026-12-13): Cmd+Shift+Y should cycle small, medium and fill the
display, not only small and medium.

## Facts so far

- Not broken: two sizes is the design from `small-window-size-toggle.md`.
  Filling the display is on Cmd+Shift+U (Ghostty's `toggle_maximize`).
- Change would be in `yabai/toggle-size.sh` only: pick the next size from the
  current width (small -> medium -> fill -> small). Fill could use
  `--grid 1:1:0:0:1:1` like `yabai/toggle-fill.sh`.
- Check: a window filled with Cmd+Shift+U then pressed with Cmd+Shift+Y, and
  `toggle_maximize` state getting out of step with a yabai fill.
- Update the skhd comment, README Ghostty section and keys table.

## Status

Done 2026-12-13 by choice on request on branch `feat/ghostty-three-size-toggle`. Tested with `skhd -k`: full cycle, odd size to small, and Cmd+Shift+U after a Y fill (goes back to medium, no conflict).
