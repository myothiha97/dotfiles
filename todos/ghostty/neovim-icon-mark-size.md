# Bigger Neovim mark in the Ghostty icon

Request (2026-12-13): the N in the Dock icon looks small next to other apps.

## Facts

- `ghostty/neovim-icon.png`: tile is 824px (100 to 924) on the 1024 canvas,
  which matches the macOS grid. The mark is only ~515px tall (about 62% of
  the tile), so it reads small.
- Fix: regenerate with the mark at ~75-80% of the tile height. Keep the tile
  size, or the whole icon gets bigger than the other Dock icons.
- `macos-custom-icon` needs a raster file (PNG), not SVG. The SVG
  (`~/Downloads/neovim-logos/neovim-mark.svg`, 602x734) is still the better
  source: render it straight at the target size so edges stay sharp.
- No perf cost. Needs a full quit and reopen of Ghostty.

## Status

Done 2026-12-13 by choice on request: `ghostty/neovim-icon-78.png`, N at 78%
of the tile height (529x643), same tile and corners as before (alpha mask
checked identical). Built from `neovim-mark.png`, the SVG's own @2x export:
ImageMagick drops the SVG's gradient fills. Old `neovim-icon.png` kept.
Undo: point `macos-custom-icon` back to `neovim-icon.png`.
