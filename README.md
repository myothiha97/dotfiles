# dotfiles

Personal terminal and window-management configuration for Linux (Omarchy, in daily use)
and macOS. Files are tracked here and symlinked to their live locations. Linux setup:
[Linux (Omarchy)](#linux-omarchy).

## Included configuration

| Folder | Purpose | Live location |
| --- | --- | --- |
| `ghostty` | Terminal appearance, rendering, and key translation | `~/.config/ghostty/config` |
| `yabai` | Window manager (floating by default, tiling on demand) and app-focus helper | `~/.config/yabai/` |
| `skhd` | Global app-focus, window and tiling shortcuts | `~/.config/skhd/skhdrc` |
| `aerospace` | Disabled floating-only fallback config | `~/.config/aerospace/aerospace.toml` |
| `tmux` | Sessions, panes, keymaps, session scripts, and persistence | `~/.tmux.conf` |
| `lazygit` | Faster log ordering, UI layout, and syntax-coloured diffs | `~/Library/Application Support/lazygit/config.yml` |
| `iina` | Video player key bindings for course playback | `~/Library/Application Support/com.colliderli.iina/input_conf/Custom.conf` |
| `karabiner` | Key remapping, including vim keys inside Finder | `~/.config/karabiner/` |
| `typora` | GitHub Dark theme for the markdown reader | `~/Library/Application Support/abnerworks.Typora/themes/` |
| `obsidian` | GitHub Dark snippets and four small plugins (Mermaid theme, focus mode, Vim scrolling) | `~/notes/professional-career/.obsidian/` |
| `yazi` | Terminal file manager layout and extra keys | `~/.config/yazi/` |
| `zshrc` | Shell completion, aliases, tools, and prompt | `~/.zshrc` |
| `herdr` | Herdr app (agent workspace) keys | `~/.config/herdr-app/` |
| `workmux` | Git worktree + tmux window per agent task, pane layout | `~/.config/workmux/config.yaml` |

Neovim is maintained separately at
[`~/.config/nvim`](https://github.com/myothiha97/nvim).

## Setup

```sh
git clone git@github.com:myothiha97/dotfiles.git ~/.dotfiles

ln -sf ~/.dotfiles/zshrc ~/.zshrc
ln -sf ~/.dotfiles/tmux/.tmux.conf ~/.tmux.conf

mkdir -p ~/.config/ghostty ~/.config/aerospace ~/.config/yabai ~/.config/skhd
ln -sf ~/.dotfiles/ghostty/config ~/.config/ghostty/config
ln -sf ~/.dotfiles/aerospace/aerospace.toml ~/.config/aerospace/aerospace.toml
ln -sf ~/.dotfiles/yabai/yabairc ~/.config/yabai/yabairc
ln -sf ~/.dotfiles/yabai/focus-app.sh ~/.config/yabai/focus-app.sh
ln -sf ~/.dotfiles/skhd/skhdrc ~/.config/skhd/skhdrc

mkdir -p ~/.config/yazi
ln -sf ~/.dotfiles/yazi/yazi.toml ~/.config/yazi/yazi.toml
ln -sf ~/.dotfiles/yazi/keymap.toml ~/.config/yazi/keymap.toml
ln -sf ~/.dotfiles/yazi/theme.toml ~/.config/yazi/theme.toml

ln -s ~/.dotfiles/karabiner ~/.config/karabiner

mkdir -p ~/.config/workmux
ln -sf ~/.dotfiles/workmux/config.yaml ~/.config/workmux/config.yaml

mkdir -p "$HOME/Library/Application Support/lazygit"
ln -sf ~/.dotfiles/lazygit/config.yml \
  "$HOME/Library/Application Support/lazygit/config.yml"

mkdir -p "$HOME/Library/Application Support/com.colliderli.iina/input_conf"
ln -sf ~/.dotfiles/iina/Custom.conf \
  "$HOME/Library/Application Support/com.colliderli.iina/input_conf/Custom.conf"

# Open Typora once first so it creates its themes folder
ln -sf ~/.dotfiles/typora/themes/github-dark.css \
  "$HOME/Library/Application Support/abnerworks.Typora/themes/github-dark.css"

# Obsidian: link every tracked file into the vault's .obsidian folder
vault="$HOME/notes/professional-career/.obsidian"
for f in $(cd ~/.dotfiles/obsidian && find . -type f | sed 's|^\./||'); do
  mkdir -p "$vault/$(dirname "$f")"
  ln -sf ~/.dotfiles/obsidian/"$f" "$vault/$f"
done

# Herdr: open the app once first so it creates ~/.config/herdr-app
ln -sf ~/.dotfiles/herdr/keys.json ~/.config/herdr-app/keys.json
```

Back up any existing real file before replacing it with a symlink.

The tmux config runs the scripts from `~/.dotfiles/tmux/` by path, so they need
no symlink, but the clone must live at `~/.dotfiles`. The session pickers use
`fzf` and fall back to a plainer menu without it (`brew install fzf`).

Local API keys and tokens belong in `~/.zshenv.local`. This file is sourced by
`zshrc` and must not be committed.

## Linux (Omarchy)

The Mac workflow on Hyprland. `zshrc`, `tmux`, `ghostty`, `yazi`, `lazygit`,
`workmux` and `obsidian` are shared with macOS. yabai, skhd, Karabiner, IINA and
AeroSpace are not used here.

| Path | Purpose | Live location |
| --- | --- | --- |
| `hypr/` | Hyprland settings and all Mac keys | `~/.config/hypr` (the whole folder) |
| `ghostty/linux.conf` | Font family and other Linux-only settings | `~/.config/ghostty/linux.conf` |
| `herdr/config.toml` | Herdr keys (`keys.json` is the macOS app) | `~/.config/herdr/config.toml` |
| `vscode/` | Keybindings and snippets | `~/.config/Code/User/` |
| `mpv/input.conf` | Player keys from `iina/Custom.conf` | `~/.config/mpv/input.conf` |
| `linux/bin/` | Small helper scripts | `~/.local/bin/` |
| `linux/omasnap/` | Screenshot folder | `~/.config/omasnap/` |
| `linux/systemd/` | Keeps Ghostty's font size apart from the desktop text size | `~/.config/systemd/user/` |
| `linux/system/` | Copies of files in `/etc` | see below |

All shortcuts are in the [keyboard manual](docs/omarchy-keys.md).

Inside `hypr/`, the files with Mac behaviour are:

- `mac-keys.lua`: Alt+H/J/K/L and Alt+arrows for windows, screenshots, closing
- `mac-cmd-ctrl.lua`: Cmd+Ctrl keys that open or focus an app, and place windows;
  Ctrl+Alt+H and L put a window on the left or right half, Ctrl+Alt+J and K switch
  the workspace layout, Cmd+Ctrl+P pins a window to workspace 0 (and puts it
  back), Cmd+Ctrl+O goes there and back, Cmd+Ctrl+Shift+P keeps a window on top. mpv is on Ctrl+Alt+O here
- `mac-app-keys.lua`: Cmd shortcuts inside ordinary apps, sent as Ctrl
- `app-switcher.lua`: Cmd+Tab in the current workspace, focused window on top
- `herdr-keys.lua`, `code-keys.lua`: keys that Herdr and VS Code get themselves
- `menu-keys.lua`: Ctrl+N, P, H and L in Omarchy's menu and in Folio (files), nowhere else
- `bind-registry.lua`: switches other keys off while one of those has focus

After an edit, run `luac -p` on the file, `hyprctl reload` and
`hyprctl configerrors`. The last one misses Lua syntax errors in required files.

```sh
ln -s ~/.dotfiles/hypr ~/.config/hypr
ln -s ~/.dotfiles/ghostty/linux.conf ~/.config/ghostty/linux.conf
ln -s ~/.dotfiles/lazygit/config.yml ~/.config/lazygit/config.yml
ln -s ~/.dotfiles/herdr/config.toml ~/.config/herdr/config.toml
ln -s ~/.dotfiles/mpv/input.conf ~/.config/mpv/input.conf
ln -s ~/.dotfiles/vscode/keybindings.json ~/.config/Code/User/keybindings.json
ln -s ~/.dotfiles/vscode/snippets ~/.config/Code/User/snippets
mkdir -p ~/.config/omasnap
ln -s ~/.dotfiles/linux/omasnap/omasnap.conf ~/.config/omasnap/omasnap.conf
ln -s ~/.dotfiles/linux/bin/* ~/.local/bin/
ln -s ~/.dotfiles/linux/systemd/ghostty-font-size.service ~/.config/systemd/user/
systemctl --user enable --now ghostty-font-size.service

# Caps Lock (hold = Control, tap = Escape), and a debugger that can attach to
# running programs as on macOS. These need root, so they are copies, not links.
sudo install -Dm644 ~/.dotfiles/linux/system/keyd.conf /etc/keyd/default.conf
sudo install -m644 ~/.dotfiles/linux/system/60-debugger-attach.conf /etc/sysctl.d/
```

VS Code's `settings.json` is not tracked: it holds work paths and this repo is public.

## Yazi

Terminal file manager with vim keys by default. Install it and the preview
helpers with:

```sh
brew install yazi ffmpegthumbnailer sevenzip jq imagemagick resvg
```

Run it with `y` (the zsh function in `zshrc`), not `yazi`, so the shell cds to
the directory you were in when you quit. Built-in keys already cover `j/k/h/l`,
`gg`/`G`, `ctrl-u`/`ctrl-d`, `v` visual mode, and `space` to toggle one file.

`keymap.toml` pulls the rest closer to vim:

- `d` cuts and `x` trashes, swapping yazi's defaults so `d` then `p` moves a
  file the way vim moves text. `X` deletes permanently
- `V` selects whole rows. Yazi's unselect mode moves to `ctrl-v`
- `ctrl-h` and `ctrl-l` leave and enter directories, matching the oil.nvim setup
- `Enter` enters directories like `l`, instead of yazi's "open". Use `o` to
  open a file
- `ctrl-e` and `ctrl-y` scroll the preview pane
- `ctrl-v` is unselect visual mode, since `V` now selects
- `F` reveals the hovered file in Finder
- `y` also puts the real files on the macOS clipboard via
  `yazi/clipboard-files.sh`, so `Cmd+V` pastes them in Finder. Yazi's own yank
  is internal to yazi and invisible to other apps
- `ctrl-o` cancels a yank, next to yazi's own `X` and `Y`

Shell commands stay on yazi's defaults: `;` runs one, `:` runs one and waits.

`yazi.toml` opens `.md` files in Typora (`o`), with `$EDITOR` as the second
choice under `O`. The macOS default for markdown is Obsidian (see
[Obsidian](#obsidian)).

`theme.toml` turns off yazi's mime-based colours for images, media, archives,
and PDFs so file names read as plain white. Directories stay blue, executables
green, and broken symlinks red.

## Typora

Markdown reader, opened from yazi with `o`. `typora/themes/github-dark.css` is
GitHub's dark palette on top of Typora's bundled `github.css`, plus Mermaid's
dark theme with curved edges. All colours are tokens at the top of the file. It
imports `github.css` from Typora's own themes folder, so only this one file is
linked. Pick it with **Themes > Github Dark**; a changed file is picked
up by selecting the theme again.

## Obsidian

The macOS default for markdown, and what nvim's `<leader>ui` opens. It is
styled to read like the Typora theme above. Only files Obsidian reads but never
writes are linked, one by one, into `~/notes/professional-career/.obsidian/`:

- `snippets/`: `github-dark.css` (GitHub palette and Typora's spacing for
  notes and the UI), `base-style.css` (UI sizes that follow the font size,
  pointer cursor, note width) and `layouts.css` (layout utility classes)
- `plugins/mermaid-github-theme/`: real dark theme for Mermaid instead of
  Obsidian's colour inversion; diagrams fit the note width and follow the font
  size, and a hover button opens a full-size view with zoom and pan
- `plugins/focus-mode/`: `Cmd+Shift+H` hides the ribbon, tabs, breadcrumbs
  and status bar
- `plugins/vim-scrolloff/`: `scrolloff=13` for Vim mode
- `plugins/vim-table-scroll/`: `Ctrl+E` / `Ctrl+Y` scroll the note while the
  cursor is in a table cell

Obsidian's own settings (`app.json`, `appearance.json`, `hotkeys.json`,
`*-plugins.json`) are not linked. They are rewritten whenever a setting
changes, and a dangling link (this repo on a branch without them) would make
Obsidian fall back to defaults and save those. Each plugin's `data.json`
(runtime state) also stays in the vault. Set these by hand on a new Mac:

- **Appearance:** theme Atom, font size 22, snippets `github-dark`,
  `base-style` and `layouts` on
- **Editor:** Vim key bindings on, Readable line length on
- **Community plugins:** turn on the four above

On Linux the same files are used. `base-style.css` ends with a Linux part: tabs
that stay visible under the window bar, no window buttons in focus mode, and a font
close to the Mac's.

The vault opens `.md` files from anywhere, so make it the default app:

```sh
duti -s md.obsidian net.daringfireball.markdown all
duti -s md.obsidian .md all
# Typora claims .md under its own type too
duti -s md.obsidian io.typora.markdown all
```

## Karabiner

The whole `~/.config/karabiner` directory is symlinked, not just
`karabiner.json`. Karabiner-Elements rewrites that file whenever you change a
setting in its UI, and an atomic rewrite replaces a symlinked file with a real
one. Linking the directory keeps every write inside the repo.

`automatic_backups/` is gitignored; Karabiner fills it on its own.

World of Warcraft rules, active only while WoW is the frontmost app: Cmd+Q,
Cmd+H, Cmd+M, Cmd+W, Cmd+Space and Cmd+Tab do nothing, so a stray key cannot
quit or hide the game, and Caps Lock is plain Control (no Escape when tapped
alone). They sit above the global Caps Lock rule, which they override.

The NuPhy F3 (Mission Control), Dictation and F6 (Do Not Disturb) keys do
nothing. The rule has no device condition, so any keyboard that sends these
key codes is affected, not only the NuPhy.

The Finder vim rule is turned off in the Karabiner UI (since 2026-12-08). When
on, it gives Finder vim motions while it is the frontmost app: `j`/`k`
move, `h`/`l` collapse and expand, `ctrl-d`/`ctrl-u` page, `gg`/`G` jump,
`y`/`p` copy and paste, `v` visual select, `x` trash. `Return` and `/` switch to
an insert mode so typing works for renaming and searching, and `Escape` switches
back. The motions also pause while a text field has focus (search box opened
with `Cmd+F` or a click, Go to Folder), using Karabiner's focused UI element role.

Rules live in `assets/complex_modifications/` but only take effect once they are
listed in `karabiner.json` under the selected profile, which is what the
Karabiner-Elements UI does under Complex Modifications.

## Yabai and skhd

Every desktop floats by default. `Cmd+Ctrl+G` turns tiling on or off for the
current desktop, until Yabai restarts. Yabai also focuses applications across
native macOS Spaces without the normal Space animation.

| Shortcut | App |
| --- | --- |
| `Cmd+Ctrl+H` | Google Chrome |
| `Cmd+Ctrl+I` | Safari |
| `Cmd+Ctrl+J` | Ghostty |
| `Cmd+Ctrl+K` | Finder |
| `Cmd+Ctrl+M` | Slack |
| `Cmd+Ctrl+N` | Neovide |
| `Cmd+Ctrl+;` | YouTube Music |
| `Cmd+Ctrl+O` | IINA |
| `Cmd+Ctrl+U` | Claude |
| `Cmd+Ctrl+,` | Obsidian |
| `Cmd+Ctrl+W` | Herdr |

`Cmd+Ctrl+L` is left unbound on purpose, so it reaches tmux (Claude pane).

The helper focuses an existing accessible window or launches the app. If Finder
has no usable window, it opens the home folder.

Window placement, in every app (overrides any app's own use of these keys):

| Shortcut | Action |
| --- | --- |
| `Cmd+Option+Arrows` | Nudge the window 20 pt (replaces Ghostty's unused `goto_split`) |
| `Cmd+Shift+C` | Center the window on its display (`yabai/center-window.sh`) |
| `Cmd+Shift+Y` | Ghostty only: cycle small (892x652 pt), the default size (152x38) and filling the display, centered (`yabai/toggle-size.sh`) |
| `Cmd+Shift+U` | Toggle filling the display and back (`yabai/toggle-fill.sh`; Ghostty keeps its own `toggle_maximize`) |

These four only work on floating windows, so not on a tiled one. Tiling keys
(only the **left** Option key, the right one still types special characters):

| Shortcut | Action |
| --- | --- |
| `Left Option+H/J/K/L` | Focus the window in that direction (with `Shift`: swap) |
| `Cmd+Ctrl+F` / `T` / `S` | Fill the desktop and back / float / flip the split |
| `Cmd+Ctrl+=` / `-` | Wider / narrower (`yabai/resize.sh`, stops before windows overlap) |
| `Cmd+Ctrl+A` | Put every window on the desktop into the grid (`yabai/tile-all.sh`) |
| `Cmd+Ctrl+]` / `Cmd+Ctrl+[` | Widen / narrow the gap between windows on this desktop |
| `Cmd+Ctrl+G` | Turn tiling on or off for the current desktop |
| `Left Option+1`-`6` | Go to that desktop (with `Shift`: send the window there, `yabai/desktop.sh`) |
| `fn` + drag | Move a window (left button) or resize it (right button) |

With tiling on, only the apps listed in `yabai/yabairc` tile. Other apps open
floating, and so do popups such as Finder's Info, settings windows and picture in
picture.
While IINA is in front, `Cmd+Ctrl` with `A`, `S` and `T` keeps IINA's own action
(audio track, subtitles, stay on top), not the tiling one.

Enable both services at login:

```sh
yabai --start-service
skhd --start-service
```

Grant both binaries access in **System Settings > Privacy & Security >
Accessibility**. The scripting addition is not used, so SIP remains enabled.

### Space switching on macOS 27

macOS 27 broke Yabai's SIP-enabled space switching
([asmvik/yabai#2822](https://github.com/asmvik/yabai/issues/2822)). Both
`yabai -m space --focus` and `yabai -m display --focus` report success while
doing nothing, so `skip_window_focus_animation` no longer suppresses the slide.

Until that is fixed upstream, `focus-app.sh` changes the Space with
[InstantSpaceSwitcher](https://github.com/jurplel/InstantSpaceSwitcher) and lets
Yabai focus the window afterwards. The macOS 27 fix is still an unmerged pull
request, so the app is built from source:

```sh
git clone https://github.com/jurplel/InstantSpaceSwitcher.git ~/projects/InstantSpaceSwitcher
cd ~/projects/InstantSpaceSwitcher
git fetch origin pull/88/head:macos27
git switch macos27
./dist/build.sh
cp -R build/InstantSpaceSwitcher.app /Applications/
```

The helper calls `ISSCli` inside the bundle, so the menu bar app does not need
to run. `skhd` is the responsible process for the synthetic gesture, so its
Accessibility grant covers it.

Hidden Spaces on an unfocused display still use the native animation, because
Yabai cannot move focus between displays on macOS 27 either.

Remove `/Applications/InstantSpaceSwitcher.app` and drop the `ISS` branch from
`focus-app.sh` once Yabai ships the fix.

AeroSpace is retained as a fallback but has `start-at-login = false`.

## Ghostty

- JetBrains Mono at 14.2 pt, macOS font thickening on at strength 120.
- New windows open at 152x38 cells (about 1301x982 pt), centered on the 1920x1080 external monitor.
  `Cmd+Shift+U` toggles between that size and filling the screen (zoom, not
  fullscreen).
  `Cmd+Shift+Y` cycles a small 892x652 pt (104x24), that size and filling
  the screen, centered (skhd + `yabai/toggle-size.sh`).
- Dark background (`#171716`) at 0.9 opacity with blur 20, and display-P3
  output.
- `Cmd+Ctrl+L` is sent to tmux as `C-M-l` to open a Claude pane (see tmux).
- `Ctrl+I` is distinct from Tab through the CSI-u sequence.
- Selected Command keys are translated to Meta keys for Neovim.
- Cmd+`n`/`p` and Cmd+`0`-`9` are translated for tmux session switching (see below).
- macOS Option is not globally treated as Alt.
- Custom app icon, `ghostty/neovim-icon-78.png` (quit and reopen to apply). `neovim-icon.png` is the older version with a smaller N.

`Cmd+Ctrl+L` is not bound in skhd, so it reaches Ghostty.

The config carries long comments on the stroke-weight dial (`font-thicken`) and
on why the session-switch keys use those exact escape sequences. Read them before
changing either. After changing a Cmd keybind, quit and reopen Ghostty: a config
reload can leave the old macOS menu shortcut (such as Cmd+0 = reset font size)
in place.

## tmux

The prefix is `Ctrl+Space`.

| Keys after prefix | Action |
| --- | --- |
| `v` / `e` | Split left-right / top-bottom in the current path |
| `h` `j` `k` `l` | Move between panes |
| `[` / `]` | Jump to the last pane (both toggle) |
| `Ctrl+h/j/k/l` | Resize panes |
| `n` / `p` / `Tab` | Next, previous, or last window |
| `c` | Create a window in the current path |
| `;` | Toggle copy mode (`Enter` also enters it) |
| `x` / `X` / `Q` | Kill pane, window, or session |
| `r` | Reload the configuration |

### Session switching

Sessions are numbered from 1 in creation order, oldest first.
`tmux/list-sessions.sh` is the single source of truth for that order, so the
pickers and the number shortcuts always agree. tmux's own ordering is by name,
which would reshuffle whenever a session is renamed.

| Keys after prefix | Action |
| --- | --- |
| `s` | Session picker, no search field: `j`/`k`, `Ctrl+n`/`Ctrl+p`, arrows, or digits `1`-`9`. `x` or `Ctrl+x` kills the row under the cursor |
| `f` | Session picker with a search field: everything types, arrows and `Ctrl+n`/`Ctrl+p` move, `Ctrl+x` kills |
| `S` | Built-in `choose-tree` |
| `Cmd+1` ... `Cmd+9` | Jump to a session by position |
| `Cmd+0` | Jump to the last session |
| `Cmd+n` / `Cmd+p` | Cycle to the next or previous session, wrapping at the ends |
| `o` | Toggle between the current pane and the `yazi` window of the `yazi-files` session (created in the current directory if missing) |

Both pickers are fzf in a popup, sharing one look. Both open with the cursor
on the session you are in, which is marked `*`, and that row carries a faint
band (`#0d2a38`) run to the popup edge so it reads without a pointer column.

The popup sets no background, so the terminal's shows through and Ghostty's
opacity and blur reach it. Its border is dimmed to `#3b4261`, the inactive
pane-border colour: tmux defaults the frame to the terminal foreground, and that
bright white ring competes with the session names inside it.

Killing a session is `Ctrl+x` in both, and `s` takes a plain `x` as well, since
it has no field competing for the key. In `f` a plain `x` has to stay typable,
or no session with an `x` in its name could be searched for. Either key asks for
`y`/`n` first, and refuses on the current session, whose client the popup runs
in, and on the last remaining session, which would stop the server.

`choose-tree` is not used for them because its row keys start at 0 and cannot
be rebased, and `display-menu` hardcodes its navigation keys. Without fzf
installed, the pickers fall back to `tmux/session-menu.sh`, a `display-menu`
version.

The Cmd shortcuts work because tmux has no Super modifier: `ghostty/config`
translates Cmd+`<digit>` into the Ctrl+`<digit>` extended-key sequence and
Cmd+`n`/`p` into `M-n`/`M-p`. The key pressed is Cmd, the key tmux matches is
Ctrl or Alt. Ghostty cannot tell whether the prefix was just pressed, so these
fire on every Cmd+key; outside the prefix tmux forwards them to the running
program.

Scripts in `tmux/`:

| Script | Role |
| --- | --- |
| `list-sessions.sh` | Session names in creation order; the shared numbering |
| `session-picker.sh` | fzf popup picker, `select` and `search` modes |
| `session-rows.sh` | The picker's numbered rows; rerun to refresh after a kill |
| `kill-session.sh` | Confirm and kill the session behind a picker row |
| `session-menu.sh` | `display-menu` fallback when fzf is missing |
| `switch-session.sh` | Jump to the session at a given position |
| `cycle-session.sh` | Move to the next or previous session, wrapping |
| `yazi-session.sh` | Toggle to and from the `yazi-files` session's `yazi` window |

### Claude pane

`Cmd+Ctrl+L` (no prefix) opens `claude --model claude-sonnet-5-5 --effort medium`
as a pane on the right edge (full height, 35% of the window) in the current
directory. Claude is the pane's own process, so the pane closes when Claude
exits, and the other panes get their previous sizes back.

If the window already has a Claude pane, the key focuses it instead: the pane
the key opened, otherwise the first pane running `claude*` (one started by
hand).

Pressing it on the pane the key opened hides that pane, and Claude keeps
running. Pressing it again in the same window brings the pane back on the right
with its conversation intact. While hidden, the pane lives in its own detached
session, `claude-pane-<n>`, sized like the pane so Claude sees no resize. The
`claude-` prefix keeps it out of the session pickers. If Claude exited while
hidden, the key opens a new one. After a hide, focus goes where it goes when
Claude exits: the pane that was active when Claude came in.

In a workmux window (one made by `workmux add`), the key works on the Claude
pane workmux started and never opens a second one: from another pane it
focuses Claude, on Claude it zooms the pane beside it so Claude is hidden and
keeps running, and pressed again it brings Claude back. It zooms instead of
moving Claude to a hidden session, so the tab's status icon and the dashboard
keep finding it. While hidden, `Cmd+H/J/K/L` stay put, as in any zoomed
window. Windows from `prefix + c` and all other windows keep the behaviour
above.

The binding is in `tmux/.tmux.conf` and the open and restore logic is in
`tmux/claude-pane.sh`, whose header explains how the restore works. The key
reaches tmux through `ghostty/config`, which sends it as `C-M-l`. skhd leaves it
unbound (Slack is on `Cmd+Ctrl+M`).

Known limits, all minor:

- The pane uses the tmux server's `PATH` and environment, not `.zshrc`. A Node
  version switched with nvm or a newly exported variable only shows up after
  the tmux server restarts.
- After a terminal resize, the old pane sizes come back scaled the way tmux
  scales them on a resize, not as exact ratios.
- The restore resets any per-window `window-size` setting (none is used here).
- If panes were added or closed while Claude was open, the saved layout no
  longer fits and tmux keeps its default resize instead.
- Only the current window is checked. A Claude pane in another window or
  session is not focused, and the key opens a new one here.
- A Claude started by hand is found by process name. Inside nvim's `:terminal`
  it is not found, so the key opens a new pane. While that Claude runs a
  command, the pane briefly shows another process name, so a press at that
  instant could open a second pane. The pane the key opened is tracked by its
  id and is always found.
- With several Claude panes, the one the key opened wins, otherwise the first
  one in pane order.
- Focusing the Claude pane unzooms the window if another pane was zoomed.
- Only the pane the key opened can be hidden (workmux windows aside, see
  above). On a Claude started by hand the key does nothing, and Claude is not
  hidden when it is the window's only pane.
- Closing the window also ends its hidden Claude (a `window-unlinked` hook in
  `tmux/.tmux.conf`). Moving the window to another session keeps it. The
  conversation can still be picked up with `claude --resume`.
- Outside tmux, Ghostty still sends the key's escape sequence, which a plain
  shell may show as a few stray characters.

### Terminal popup

`prefix + u` shows a floating shell that belongs to the current window, in a
popup (90% wide and high, rounded border, title ` Agent `, the same look as
tmux-claude-hatch). Run claude, codex or anything in it. `prefix + u` inside it
hides it with everything still running; `prefix + u` in the same window shows
it again. Each window has its own popup, started in the directory of the pane
where it was first opened.

- The shell lives in a hidden `popup-<window number>` session with its status
  bar off, and the popup runs a tmux client attached to it (`tmux/popup.sh`).
  That is why every tmux key works inside it: a popup alone sends all keys to
  its command and cannot be hidden.
- An agent started in it is a normal tmux pane, so its workmux hooks list it in
  the `prefix + i` dashboard. Killing it there (`x`) ends the popup's session,
  and the next `prefix + u` opens a fresh shell. Exiting the shell does the same.
- `prefix + i` inside the popup hides it and opens the dashboard on the
  terminal. A dashboard jump (`Enter`, `l`) to an agent in a popup goes to that
  popup's window and shows the popup (both run through `popup.sh dashboard`).
- `prefix + o` inside the popup closes it and shows yazi in the terminal under
  it (a popup shows stale image previews). `prefix + o` from yazi goes back and
  reopens the popup.
- Closing the window ends its popup session (a `window-unlinked` hook).
  `list-sessions.sh` keeps `popup-*` out of the session pickers.
- If a step fails, `popup.sh` shows `popup.sh: <command> failed` instead of a
  popup that just closes.

Test after a tmux upgrade or a change to `popup.sh`, `yazi-session.sh` or the
`prefix + i` binding:
`tmux/test-popup.sh` (isolated servers, PASS/FAIL per check, live tmux untouched).

Known limits:

- Keys that switch sessions (`prefix + s`/`f`, `Cmd+0`-`9`, `Cmd+n`/`p`) act on
  the popup's own client, so the other session shows inside the popup. Hide the
  popup first.
- A popup agent's status icon is not in the window list (it is set on the
  hidden session's window); the dashboard shows it.
- Cmd+Ctrl+L inside the popup acts on the popup's session, not the window under it.
- One terminal per popup: if two terminals open the same window's popup, the
  second takes it over, and `prefix + u` in the first no longer hides it.

### workmux (parallel agents)

[workmux](https://workmux.dev) (`brew install workmux`) runs each agent task in
its own git worktree and tmux window, so parallel agents never edit the same
files. Config: `workmux/config.yaml`.

- `workmux add <branch>` creates the worktree (next to the repo, in
  `<project>__worktrees/`), copies `.env*` into it, and opens a window named
  after the branch with a Nerd Font branch icon in front (as in workmux's
  demo): `nvim` on the left, `claude` on the right at 35%.
- `workmux merge` merges the branch and cleans up; `workmux remove` drops it.
- Each agent window shows its status after its name in the status bar: 🤖
  working, 💬 waiting for input (for example a permission prompt), ✅ done.
  The icon comes from Claude hooks (`workmux set-window-status`) and is read
  as a plain option in `window-status-format`, so no shell runs on redraw.

| Keys after prefix | Action |
| --- | --- |
| `i` | Dashboard popup: every agent with status, diff and a live preview. `Enter`, `l` or `C-l` go to it, `x` kill it (asks y/n), `X` kill it at once, `d` diff, `Tab` worktrees view, `q` or `prefix + i` close |
| `y` | `display-message` (tmux's default `i`, moved to make room) |
| `Y` | Switch the Claude account between work and personal |

These come from a patched build, because workmux has no setting for dashboard
keys. One patch file per change, in `workmux/`:

- `agent-column.patch`: an `Agent` column (`claude`, `codex`, ...) right after
  `#`, so Claude and Codex rows are told apart. It is part of the default
  columns rather than set in `config.yaml`, so the plain workmux (after a
  `brew upgrade`, before the rebuild) still reads the config.
- `jump-keys.patch`: `l` and `C-l` jump like `Enter`.
- `kill-key-x.patch`: `x` kills the selected agent after a `y`/`n` confirm, `X`
  kills it at once. Stock workmux confirmed only for a *working* agent and
  killed idle or done ones without asking; now `x` (and the palette and
  right-click "Kill agent") always asks. `x` used to hide the remote servers
  tip, which a click still does.
- `prefix-closes-popup.patch`: tmux sends every key to an open popup, so
  `prefix + i` used to arrive as `Ctrl+Space`, `i` and enter input mode. Now
  it closes the dashboard, in every mode, and any other `prefix + <key>` does
  nothing there, so tmux muscle memory never fires a dashboard key. Tied to
  the `C-Space` prefix.
- `select-current-agent.patch`: opens on the agent you are on (its pane or its
  window) instead of row 1; from a non-agent window still row 1.

`workmux/build-jumpkeys.sh` builds Homebrew's workmux version with every
`workmux/*.patch` into `~/.local/bin/workmux-jumpkeys` (needs
`brew install rust`, a few minutes). Homebrew's `workmux` is untouched and
everything else keeps using it. `prefix + i` runs `workmux/dashboard.sh`, which
opens the patched dashboard only when its version matches Homebrew's. After
`brew upgrade workmux` it opens the plain dashboard (`Enter` only) and says to
rerun the build script. If the script's patch step fails, upstream changed that
code: update the patch, or delete a patch file to drop just that change.

The dashboard runs only while its popup is open. The workmux sidebar
(`workmux sidebar`) is not bound: while on, it adds tmux hooks on window and
session switches, polls every 2 seconds and runs one process per window.

`Y` sets `CLAUDE_CONFIG_DIR` in tmux's global environment (`~/.claude-work`
for work, unset for personal, same as `cl`) and shows a message. The status bar
shows `claude:<account>`. Work is the default when tmux starts. `cl` (personal)
and `clw` (work) ignore the toggle and always open their own account. Windows
opened before a switch keep their account.

Known limits:

- The status icon needs the workmux hooks in that account's Claude
  `settings.json` (`~/.claude-work` and `~/.claude`). Each hook call costs
  about 0.2 s, and Claude waits for it on every prompt, tool call and stop.
- workmux replaced tmux-claude-hatch. Its old `claude-<hash>` sessions
  keep running until killed.

Testing notes (isolated server, `tmux -L test`):

- A client started inside a test pane needs `env -u TMUX`, or tmux refuses to
  nest and exits at once, which looks like a successful detach.
- With `TMUX` unset, a script's plain `tmux` calls go to the live server. Put
  a wrapper first in `PATH` that runs `tmux -L test "$@"`. workmux follows
  `TMUX` too: running `workmux set-window-status` in a live pane changes that
  live window.
- The prefix is `C-Space`, not `C-b`, when the test server loads this config.
- Send keys to the pane running the test client (`send-keys -t <outer>`), so
  they go through the client's key tables like a real key press.

### Status bar

Plain text, no powerline pills: session name on the left, the Claude account,
clock and date on the right, windows as `<index>:<name>` (plus a workmux
status icon on agent windows). The background is `default` rather than a
hex colour so Ghostty's opacity and blur show through. Colours are tokyonight
blue `#7aa2f7` for the accent, `#565f89` for dim text, `#c0caf5` for the
default foreground. `tmux/COLORS.md` records every colour tried, why the
rejected ones went, and how to regenerate a lighter or darker ladder.

### Plugins

TPM is installed at `~/.tmux/plugins/tpm`; install plugins with `Prefix+I`.
`tmux-resurrect` and `tmux-continuum` (session save and restore across reboot)
are commented out in `.tmux.conf` for now.

## IINA

IINA is the default video player, used for watching course videos. `iina/Custom.conf`
is a copy of the bundled `IINA Default` binding set with the speed keys rebound. The
built-in sets live inside the app bundle and cannot be edited, so a full copy is the
supported way to change them.

| Shortcut | Speed change |
| --- | --- |
| `Cmd+]` / `Cmd+[` | Faster or slower by 1.0x |
| `Ctrl+]` / `Ctrl+[` | Faster or slower by 0.5x |
| `Cmd+Ctrl+]` / `Cmd+Ctrl+[` | Faster or slower by 0.25x |
| `Opt+Cmd+]` / `Opt+Cmd+[` | Faster or slower by 10 percent, left at the default |
| `Cmd+\` | Back to 1x |

The defaults multiplied the rate (`Cmd+]` doubled it), which overshoots for lecture
video. These add a flat amount instead, and nothing clamps the result, so repeated
presses will run past any useful speed. `Cmd+\` resets.

The file is inert until it is selected: **Preferences > Key Bindings > Configuration**
must be set to `Custom`. IINA reads the file at that moment and does not watch it
afterwards, so edits made outside the app need the dropdown toggled away and back, or
a restart. Editing bindings inside IINA rewrites the file, which may replace the
symlink with a regular file; check `git status` here after doing that.

Playlist behaviour for a course folder is set under **Preferences > General**: turn on
`Add files in the same folder automatically` and `Play next item automatically`, plus
`Resume last playback position` to continue a part-watched video. Those are app
preferences, not part of this config file, so they are not tracked here.

## zsh and lazygit

Useful aliases include `vim`/`vi` for Neovim, `g` for Git, `lg` for Lazygit,
`pn` for pnpm, `tm` and `tx` for tmux, and `cc` for Claude Code. `copybr` copies the current
Git branch name.

Lazygit uses Git's default commit order to avoid slow full-history sorting. Its
command log is hidden, and the focused side panel expands.

### Syntax-coloured diffs (delta)

The diff panel pipes through [delta](https://github.com/dandavison/delta)
(`brew install git-delta`, 0.19.2) for syntax colours only. Theme `TwoDark`
(built in, Atom One Dark style), with GitHub dark green/red line backgrounds.
Every flag is explained in `lazygit/config.yml`.

- The text is line-for-line the same as plain `git diff`: same headers, `+`/`-`
  markers, tabs and long lines. Navigation, staging and keys do not change.
- Only lazygit uses it. Plain `git diff` in a shell and nvim are unaffected.
- `|` (cycle pagers) does nothing here: with one pager, lazygit shows
  "No other pagers configured". The plain view is not one of the choices.
- Undo: delete the `diffRenderers` block.

Known limitations and concerns:

- **Old instability, cause unknown.** delta was disabled once (2026-06-29) as
  "unstable in the diff view", with no record of why. `--dark` skips delta's
  terminal colour query, the most likely suspect, but that is not proven. If
  it happens again, note what was on screen before turning it off.
- **Cost:** one delta process per diff shown, ~30 ms for a normal diff,
  ~140 ms for 4,000 lines. Holding `j` through many files starts one per stop.
- **Colours do not match nvim.** delta uses TextMate themes, nvim uses
  treesitter, so even a custom theme only matches roughly. See
  `todos/lazygit/sync-delta-with-nvim-theme.md`.
- **No GitHub Dark theme.** It needs `bat`, a third-party `.tmTheme`, and a bat
  cache matching delta's bundled bat, or delta silently falls back.
- **Diff panel only.** The staging view and merge-conflict resolver are drawn
  by lazygit and stay uncoloured.

Lazygit's `state.yml` is intentionally not tracked because it contains changing
runtime state.

## Herdr

The Herdr desktop app is the agent workspace, kept apart from Ghostty + tmux
so its keys never clash with the tmux ones. Only `keys.json` is tracked. The
rest of `~/.config/herdr-app/` is written by the app (shipped mods, type files,
data). `settings.json` stays untracked because the app's Settings window
rewrites it, and an atomic rewrite would replace a symlink with a real file.

Herdr does not see edits made through a symlink. After editing `keys.json`
here, run `touch -h ~/.config/herdr-app/keys.json` to reload it. Invalid keys
are reported in `~/.config/herdr-app/keys.error`, and the app keeps the last
good version.

| Shortcut | Action |
| --- | --- |
| `Ctrl+1..9` | Go to space 1-9 |
| `Cmd+Alt+]` / `Cmd+Alt+[` | Next / previous space |
| `Cmd+N` | New space |
| `Cmd+1..9` | Go to tab 1-9 |
| `Cmd+Shift+]` / `Cmd+Shift+[` | Next / previous tab (`Ctrl+Tab` / `Ctrl+Shift+Tab` too) |
| `Cmd+T` / `Cmd+W` | New / close tab |
| `Cmd+D` / `Cmd+Shift+D` | Split pane right / down |
| `Cmd+Shift+W` | Close pane |
| `Cmd+B` | Show or hide the sidebar |
| `Cmd+Shift+L` | Switch layout |
| `Cmd+/` | All shortcuts |

`Ctrl+1..9` and `Ctrl+V` (paste image) are taken from the program in the pane,
so Neovim inside Herdr loses `Ctrl+V` (visual block). `Ctrl+Alt+Shift+Esc` sets
`keys.json` aside and restores the defaults.

## AI agents

`agents/` holds the rules and settings every coding agent shares (Claude Code,
Codex, opencode, and any future one), so one workflow works in all of them.
Skills and memory stay private in `~/.agents`. Setup on a new machine: clone the
private `~/.agents` repo (or create it with a `skills/` folder), link
`AGENTS.md`, `settings` and `bin` into it from here, then run
`~/.agents/bin/link-agents.py --all`.
Details: [`agents/README.md`](agents/README.md).

## Adding another config

1. Move the live file into an app folder in `~/.dotfiles`.
2. Symlink it back to its live location.
3. Commit the tracked file and README change.

See `notes.md` for known issues and `todos/` for deferred ideas (one file per
idea, indexed in `todos/README.md`).
