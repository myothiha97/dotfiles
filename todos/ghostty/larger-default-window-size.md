# Larger default window size

Request (2026-12-01): open new Ghostty windows at the size shown in a
screenshot, larger than the current 111x26 default.

## Facts

- Size is in cells (`window-width` / `window-height`), so it depends on
  `font-size = 14.2` and `adjust-cell-height = 35%`.
- `window-position-x/y` center the window and must be recomputed with the size.
- `yabai/toggle-size.sh` (Cmd+Shift+Y) uses fixed point sizes and does not
  read the default size, so it must be updated with it.

## Status

Done 2026-12-01 by choice on request: default 152x38 (about 1301x982 pt),
position 309,49. 2026-12-09: Cmd+Shift+Y medium set to the default, a
1300x990 yabai frame (measured: 152x38 in tmux), so it toggles small and the
default.
