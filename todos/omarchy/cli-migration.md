# Move the CLI setup to Omarchy

Request (2026-12-23): bring the whole terminal setup to Omarchy with every
feature working as it does on macOS. GUI apps are out of scope.

## Facts

- Size: about 4 hours in total. Most files run unchanged; Neovim has only a few
  Mac-only lines outside `neovide.lua`.
- Try Omarchy is a virtual machine. CLI results there carry over to a real
  install, hardware results (monitor, sleep, audio) do not.
- Command is Super there, and most Ghostty keybinds use Cmd. Test swapping Alt
  and Super first: many of those keybinds only send Alt keys anyway.

## Needs a Linux version

- `yazi/clipboard-files.sh` (AppleScript), `copybr` (`pbcopy`)
- Homebrew, pnpm and Ruby paths in `zshrc`, lazygit's config path
- Caps Lock as Ctrl/Esc (200 ms tap) and the key repeat speed
- the patched workmux build (`workmux/build-jumpkeys.sh`, same version)

## Safety

- Work in a separate copy. Live configs are symlinks into this repo, so a
  branch switch here changes the Mac at once.
- Do not run the README setup as is: `ln -sf` overwrites Omarchy's own files.
- Keep Omarchy's login shell and start zsh only inside Ghostty.
- Keep `clipboard-read = ask`. Copy no secrets, SSH keys or logins.
- Do not run `agents/bin/link-agents.py` there before reviewing it. It moves
  folders.
- In Try Omarchy, share a project folder only, never the home folder.

## Done when

Checked in Try Omarchy, before any partitioning:

- Neovim: completion, definitions, formatting, Copilot, one Go and one Node
  debug session
- every tmux, workmux and Claude pane key
- copy and paste between Neovim, tmux, yazi and the browser
- lazygit, yazi and every alias

Unknown until then: language servers on ARM Linux, and Mac/Linux command
differences in the tmux scripts.

## Status

Open. Deferred to 2027.
