# Larger default window size

Request (2026-12-01): open new Ghostty windows at the size shown in a
screenshot, larger than the current 111x26 default.

## Facts

- Size is in cells (`window-width` / `window-height`), so it depends on
  `font-size = 14.2` and `adjust-cell-height = 35%`.
- `window-position-x/y` center the window and must be recomputed with the size.
- `yabai/toggle-size.sh` (Cmd+Shift+Y) uses fixed point sizes, small 892x652
  and medium 1284x960. It does not read the default size.

## Status

Done 2026-12-01 by choice on request: default 152x38 (about 1301x982 pt),
position 309,49. Cmd+Shift+Y kept as is: from a new window the first press
shrinks to small, then it toggles small and medium. Medium is now close to the
default, so it could become the default size if wanted.
