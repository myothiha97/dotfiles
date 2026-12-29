# Todos

Backlog and decision record. One file per idea. Nothing here is in the config
unless its own file says so.

Read the change gate in `CLAUDE.md` before acting on anything in this folder.
Items here are **collected, not executed**: they get triaged together in a
planned session, never picked up on impulse.

Ideas are grouped by app, in a folder named like the app's folder at the repo
root (`tmux/`, `zsh/`, `ghostty/`, `yabai/`, ...). A folder is created when its
first idea arrives. Two folders are not apps:

| folder                 | what it holds                                       |
| ---------------------- | --------------------------------------------------- |
| [`agents/`](#agents)   | shared agent setup (`agents/`): rules, memory, skills |
| [`ghostty/`](#ghostty) | terminal config, keybinds, rendering                |
| [`git/`](#git)         | git config (`~/.gitconfig`, not tracked yet)        |
| [`hypr/`](#hypr)       | Hyprland keys and window rules (Omarchy)            |
| [`lazygit/`](#lazygit) | lazygit config and its diff pager                   |
| [`omarchy/`](#omarchy) | moving this setup to Omarchy (Linux)                |
| [`skhd/`](#skhd)       | global hotkeys (skhd) and the yabai calls they make |
| [`tmux/`](#tmux)       | tmux config and its scripts                         |
| [`workmux/`](#workmux) | workmux config, dashboard and worktree windows      |
| [`typora/`](#typora)   | Typora themes                                       |
| [`yazi/`](#yazi)       | yazi file manager config and openers                |
| [`zsh/`](#zsh)         | zsh config, completion, prompt                      |
| `process/`             | how the config is worked on, not what it contains   |
| `done/`                | shipped and verified; kept for the reasoning        |

Status column meanings:

- **open**: real remaining work, not started or partly done
- **parked**: built or investigated, deliberately inactive; do not revive
  without a reason stated in the file
- **record**: a log of a past decision, not work to do
- **done**: shipped; the file is kept for what it measured or decided

To add an idea: create one file in the matching folder, add its row below
(and the folder's row above if it is new).

---

## agents

| file | hook | status |
| ---- | ---- | ------ |
| [`codex-sync.md`](agents/codex-sync.md) | remaining gaps for Codex CLI to match Claude Code: memory hook check, unconverted repos, plugins, config warnings | open |

## ghostty

| file                                                         | hook                                                                                          | status |
| ------------------------------------------------------------ | --------------------------------------------------------------------------------------------- | ------ |
| [`native-ghostty-splits.md`](ghostty/native-ghostty-splits.md) | Ghostty splits as a tmux replacement; on branch `unstable/ghostty-native-splits`, untested    | open   |
| [`small-window-size-toggle.md`](ghostty/small-window-size-toggle.md) | Cmd+Shift+Y toggles small 111x26 and medium 160x40, Cmd+Shift+U full screen; default later changed to 152x38; made by choice on request | done |
| [`larger-default-window-size.md`](ghostty/larger-default-window-size.md) | new windows open at 152x38, centered; made by choice on request | done |
| [`three-size-toggle.md`](ghostty/three-size-toggle.md) | Cmd+Shift+Y cycles small, medium and fill instead of two sizes; made by choice on request | done |
| [`neovim-app-icon.md`](ghostty/neovim-app-icon.md) | Neovim mark as the Ghostty Dock icon, on a generated 1024x1024 rounded square; made by choice on request | done |
| [`neovim-icon-mark-size.md`](ghostty/neovim-icon-mark-size.md) | N at 78% of the Dock icon tile (`neovim-icon-78.png`), old PNG kept; made by choice on request | done |

## git

| file | hook | status |
| ---- | ---- | ------ |
| [`delta-as-git-pager.md`](git/delta-as-git-pager.md) | syntax-coloured `git diff` in the shell via `core.pager = delta`; deferred, diffs are read in lazygit | open |

## hypr

| file | hook | status |
| ---- | ---- | ------ |
| [`zen-browser-key.md`](hypr/zen-browser-key.md) | Cmd+Ctrl+I opens Zen instead of Firefox, and the browser keys work in Zen; made by choice on request | done |

## lazygit

| file | hook | status |
| ---- | ---- | ------ |
| [`delta-nvim-theme.md`](lazygit/delta-nvim-theme.md) | syntax-coloured diffs via delta (TwoDark); made by choice on request; old instability cause still unknown | done |
| [`sync-delta-with-nvim-theme.md`](lazygit/sync-delta-with-nvim-theme.md) | generate a delta theme from the nvim palette so both match; approximate only (TextMate vs treesitter) | open |

## omarchy

| file | hook | status |
| ---- | ---- | ------ |
| [`cli-migration.md`](omarchy/cli-migration.md) | whole terminal setup on Omarchy, tested in Try Omarchy first; about 4 hours; deferred to 2027 | open |

## skhd

| file | hook | status |
| ---- | ---- | ------ |
| [`window-keys-all-apps.md`](skhd/window-keys-all-apps.md) | Ghostty window keys (Cmd+Shift+U/C, Cmd+Opt+Arrows) in every app; overrides app keys by choice | done |
| [`neovide-obsidian-focus-keys.md`](skhd/neovide-obsidian-focus-keys.md) | Cmd+Ctrl+N to Neovide, Obsidian to Cmd+Ctrl+,; Preview has no key now; made by choice on request | done |

## tmux

| file | hook | status |
| ---- | ---- | ------ |
| [`session-picker-open-latency.md`](tmux/session-picker-open-latency.md) | picker opens in ~130 ms; ~70 ms is forks before fzf, one `list-sessions` would cut it | open |
| [`claude-hatch-agent-layer.md`](tmux/claude-hatch-agent-layer.md) | Claude sessions in hidden popup sessions (tmux-claude-hatch), kept out of the session pickers; prefix + Y account switch; made by choice on request | done |
| [`claude-popup-simplify.md`](tmux/claude-popup-simplify.md) | Claude popup back to plugin defaults: drop ctrl-f hide (picker keeps ctrl-f), revert no-switch open from the picker; made by choice on request | done |
| [`claude-hatch-key-rotation.md`](tmux/claude-hatch-key-rotation.md) | rotate prefix + y/u/i: popup to u, picker to i, display-message to y; made by choice on request | done |
| [`yazi-return-missing-pane.md`](tmux/yazi-return-missing-pane.md) | prefix + o from yazi does nothing if the remembered pane is gone: tmux 3.8 `display-message -p -t` exits 0 on a missing pane | open |
| [`keyboard-scroll-no-prefix.md`](tmux/keyboard-scroll-no-prefix.md) | Shift+PageUp enters copy mode and scrolls without the prefix; made by choice on request; Ghostty's shift+page_up default not tested | done |
| [`workmux-agent-overview.md`](tmux/workmux-agent-overview.md) | workmux replaces tmux-claude-hatch: worktree per agent, prefix + i dashboard popup, status icon in window list; made by choice on request | done |
| [`yazi-hatch-leftover.md`](tmux/yazi-hatch-leftover.md) | yazi-session.sh keeps unused tmux-claude-hatch popup-return code after the workmux switch; delete it and retest prefix + o | done |
| [`copy-mode-on-semicolon.md`](tmux/copy-mode-on-semicolon.md) | prefix + ; toggles copy mode; prefix + [ / ] run last-pane; paste-buffer dropped; made by choice on request | done |
| [`terminal-popup.md`](tmux/terminal-popup.md) | prefix + u floating shell per window in a popup (hatch look, no plugin), prefix + o yazi flow, workmux-tracked, tmux/test-popup.sh; made by choice on request | done |
| [`claude-pane-toggle.md`](tmux/claude-pane-toggle.md) | Cmd+Ctrl+L hides the Claude pane (break-pane to a hidden session) and shows it again with Claude still running; made by choice on request | done |
| [`launchd-tmux-server.md`](tmux/launchd-tmux-server.md) | start the tmux server from a LaunchAgent so Ghostty quits cleanly and "Stop Running in Background" cannot kill tmux | open |

## typora

| file | hook | status |
| ---- | ---- | ------ |
| [`outline-pointer-cursor.md`](typora/outline-pointer-cursor.md) | hand cursor on outline items; Typora sets it already, cause unknown | open |

## workmux

| file | hook | status |
| ---- | ---- | ------ |
| [`dashboard-preview-toggle.md`](workmux/dashboard-preview-toggle.md) | one key to hide/show the dashboard preview; 0.1.288 only resizes it (`-`/`+`) | open |
| [`diff-view-file-jump.md`](workmux/diff-view-file-jump.md) | lazygit-style next/previous file keys in the dashboard diff view; today mouse click only | open |
| [`claude-pane-toggle.md`](workmux/claude-pane-toggle.md) | Cmd+Ctrl+L hides/shows the Claude pane of a workmux window (zoom), never opens a second Claude there; made by choice on request | done |
| [`dashboard-jump-key-l.md`](workmux/dashboard-jump-key-l.md) | `l` / `Ctrl+l` as extra jump-to-agent keys; built as a patched dashboard in PR #21, kept local (personal preference) | done |
| [`copy-local-claude-rules.md`](workmux/copy-local-claude-rules.md) | copy gitignored `CLAUDE.md` / `.claude/` into new worktrees so their Claude sees repo rules | open |
| [`sidebar.md`](workmux/sidebar.md) | `workmux sidebar` agent column; deferred for its tmux hooks and 2 s polling; measure first | open |

## yazi

| file | hook | status |
| ---- | ---- | ------ |
| [`enter-as-l-and-md-opener.md`](yazi/enter-as-l-and-md-opener.md) | Enter acts like `l`; markdown opens in Typora, not Neovide | done |

## zsh

| file | hook | status |
| ---- | ---- | ------ |
| [`disable-autocomplete-listing.md`](zsh/disable-autocomplete-listing.md) | turn off the zsh-autocomplete listing while typing; made by choice on request | done |
| [`nvim-cd-on-exit.md`](zsh/nvim-cd-on-exit.md) | `n` wrapper to cd into nvim's last cwd on exit; works in a fresh shell, fails in live panes | open |
