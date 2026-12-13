# Neovim app icon for Ghostty

Request (2026-12-13): use the Neovim mark as the Ghostty Dock icon. The user
tried to set it and it was not applied.

## Facts

- `ghostty/config` still has `macos-icon = custom` and
  `macos-custom-icon = /Users/mtkh97/.dotfiles/ghostty/tm-icon-2.png`.
- `tm-icon-2.png` is 1024x1024 with the rounded-square macOS look drawn in.
- Source: `~/Downloads/neovim-logos/neovim-mark.png`, 1204x1468, transparent,
  not square. It would need padding to a 1024x1024 canvas, and probably a
  rounded-square background, to look like the other Dock icons.
- Cause of "not applied" is not proven. Custom icons need a full quit and
  reopen of Ghostty (see the comment in the config).

## Status

Done 2026-12-13 by choice on request: `ghostty/neovim-icon.png` (1024x1024,
dark rounded square, Neovim mark centered) set as `macos-custom-icon`.
`ghostty +validate-config` is clean. Needs a full quit and reopen of Ghostty.
Undo: point `macos-custom-icon` back to `tm-icon-2.png`.
