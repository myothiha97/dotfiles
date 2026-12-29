# Keyboard manual (Omarchy)

The shortcuts of this desktop. Omarchy calls the Cmd key "Super".
`Cmd+Shift+K` opens a searchable list of every active shortcut.

## The idea

| Keys | Used for |
| --- | --- |
| `Alt` | Windows and workspaces: move the focus, swap, switch |
| `Cmd+Ctrl` | Open or focus an app, and place windows |
| `Ctrl+Alt` | Half screen and workspace layout |
| `Cmd` | Shortcuts inside the app, as on the Mac |
| Caps Lock | Hold it for `Ctrl`, tap it for `Esc` |

## Windows

| Key | Action |
| --- | --- |
| `Alt+H` `Alt+J` `Alt+K` `Alt+L` | Focus the window left, below, above, right |
| `Alt+Shift+H` `Alt+Shift+J` `Alt+Shift+K` `Alt+Shift+L` | Swap with the window on that side |
| `Alt+Left` `Alt+Down` `Alt+Up` `Alt+Right` | Same as Alt+H/J/K/L. With Shift they swap. In ordinary apps Left and Right move by word instead |
| `Cmd+Tab` | Last used window in this workspace. Hold Cmd and tap Tab to go further back |
| `Cmd+Shift+Tab` | The other way |
| `Cmd+W` | Close the window. In a browser: close the tab |
| `Cmd+Q` | Close the window |
| `Cmd+M` | Minimize to the dock |

### Size and place

| Key | Action |
| --- | --- |
| `Cmd+F` | Full screen, or normal again |
| `Cmd+Ctrl+F` | Fill the workspace, the top bar stays visible. Again: normal |
| `Ctrl+Alt+H` / `Ctrl+Alt+L` | Left / right half of the screen, full height |
| `Cmd+Ctrl+=` / `Cmd+Ctrl+-` | Wider / narrower |
| `Cmd+Shift+=` / `Cmd+Shift+-` | Move the bottom edge down / up |
| `Cmd+Ctrl+]` / `Cmd+Ctrl+[` | Wider / narrower gap between windows |
| `Cmd+Ctrl+S` | Side by side, or one above the other |
| `Cmd+Ctrl+T` | Float the window, or tile it again |
| `Cmd+Shift+C` | Center a floating window |
| `Cmd+Alt+Left` `Cmd+Alt+Down` `Cmd+Alt+Up` `Cmd+Alt+Right` | Move a floating window a little |
| `Cmd+Shift+Y` | In Ghostty: small, medium, then tiled again |

With the mouse: hold Cmd and drag with the left button to move a window, with the
right button to resize it.

### Pinned window

| Key | Action |
| --- | --- |
| `Cmd+Ctrl+P` | Pin: move the window to workspace 0 and go along. Again: put it back where it was |
| `Cmd+Ctrl+O` | Go to workspace 0. Again: go back to where you were |
| `Cmd+Ctrl+Shift+P` | Keep the window on top, on every workspace. Again: put it back |

Workspace 0 disappears when its last window leaves. Alt+H/J/K/L skip a window that
is kept on top.

## Workspaces

| Key | Action |
| --- | --- |
| `Alt+1` ... `Alt+0` | Go to workspace 1 to 10 (0 is 10) |
| `Alt+Shift+1` ... `Alt+Shift+0` | Move the window to that workspace |
| `Cmd+Ctrl+Tab` | The workspace you were on before |
| `Ctrl+Alt+J` / `Ctrl+Alt+K` | Next / previous layout: tiling, floating, scrolling |
| `Cmd+Ctrl+G` | Tiling on or off in this workspace |
| `Cmd+Ctrl+A` | Tile every window here |

In a floating workspace the focused window comes to the front. Only one that is
kept on top stays above it.

## Apps

Opens the app in this workspace. If it is already open, goes to it.

| Key | App |
| --- | --- |
| `Cmd+Ctrl+H` | Google Chrome |
| `Cmd+Ctrl+I` | Zen Browser |
| `Cmd+Ctrl+J` | Ghostty |
| `Cmd+Ctrl+K` | Files (Folio) |
| `Cmd+Ctrl+M` | Slack |
| `Cmd+Ctrl+N` | Neovide |
| `Cmd+Ctrl+U` | Claude |
| `Cmd+Ctrl+W` | Herdr |
| `Cmd+Ctrl+,` | Obsidian |
| `Cmd+Ctrl+;` | YouTube Music |
| `Ctrl+Alt+O` | mpv |
| `Cmd+Return` | New terminal |

## Inside apps

In ordinary apps such as Chrome, Slack, Obsidian and Folio. Terminals, Neovide,
mpv, VS Code and Herdr have their own Cmd keys.

| Key | Action |
| --- | --- |
| `Cmd+C` `Cmd+X` `Cmd+V` `Cmd+A` | Copy, cut, paste, select all |
| `Cmd+Shift+V` | Paste as plain text |
| `Cmd+Z` / `Cmd+Shift+Z` | Undo / redo |
| `Cmd+S` `Cmd+O` `Cmd+N` `Cmd+P` | Save, open, new, print |
| `Cmd+T` / `Cmd+Shift+T` | New tab / reopen the closed tab |
| `Cmd+Shift+[` / `Cmd+Shift+]` | Previous / next tab |
| `Cmd+H` / `Cmd+L` | Chrome only: previous / next tab |
| `Cmd+[` / `Cmd+]` | Back / forward |
| `Cmd+R` / `Cmd+Shift+R` | Reload / reload without cache |
| `Cmd+Shift+L` | Address bar, in every browser |
| `Cmd+L` | Address bar, except in Chrome (next tab) |
| `Cmd+G` | Find next. `Ctrl+F` starts the search, because Cmd+F is full screen |
| `Cmd+=` / `Cmd+-` | Zoom in / out |
| `Cmd+B` `Cmd+I` `Cmd+U` | Bold, italic, underline |
| `Cmd+,` | Settings |
| `Cmd+Alt+I` / `Cmd+Alt+J` | Developer tools / browser console |
| `Cmd+Left` / `Cmd+Right` | Start / end of the line. With Shift: select |
| `Cmd+Up` / `Cmd+Down` | Start / end of the text. With Shift: select |
| `Alt+Left` / `Alt+Right` | One word left / right. With Shift: select |
| `Alt+Backspace` | Delete a word |
| `Cmd+Backspace` | Delete to the start of the line. Also in Ghostty |

Obsidian only: `Cmd+Shift+H` focus mode (hides every bar), `Cmd+H` left sidebar,
`Cmd+L` right sidebar, `Cmd+Shift+F` search all notes, `Cmd+Alt+N` new folder,
`Cmd+D` delete note.

## Omarchy menu and Folio

Next to the arrow keys, and only in these two:

| Key | Action |
| --- | --- |
| `Ctrl+N` / `Ctrl+P` | Down / up |
| `Ctrl+L` | Open the item, submenu or folder |
| `Ctrl+H` | Back |

## Terminal, tmux and Neovim

These keep their Mac keys. Different from other apps while Ghostty has focus:

| Key | Action |
| --- | --- |
| `Cmd+H` `Cmd+J` `Cmd+K` `Cmd+L` | Move between tmux and Neovim panes |
| `Cmd+1` ... `Cmd+0` | Go to tmux or Neovim, so use Alt+number for workspaces |
| `Cmd+W`, `Cmd+F` | Go to Neovim when it is in front |
| `Cmd+3` `Cmd+4` `Cmd+5` | Screenshots. Right after the tmux prefix: switch session |
| `Cmd+T` | New Ghostty tab |
| `Cmd+=` / `Cmd+-` | Font size |

The tmux keys (prefix `Ctrl+Space`) are in the [README](../README.md#tmux).

## Screenshots

Saved in `~/Pictures/screen-shorts`.

| Key | Action |
| --- | --- |
| `Cmd+3` | The whole screen |
| `Cmd+4` | A part that you drag over |
| `Cmd+5` | Pick a window or a part |
| `Cmd+Ctrl+C` | Capture menu, also for recordings |

## System

| Key | Action |
| --- | --- |
| `Cmd+Space` | Omarchy menu |
| `Cmd+Alt+Space` | Apps |
| `Cmd+Shift+K` | List of all shortcuts |
| `Cmd+Ctrl+Q` | Lock the screen |
| `Cmd+Esc` | Restart, shut down and so on |
| `Cmd+/` / `Cmd+Shift+/` | Make everything on the screen bigger / smaller. Cmd+/ does not work in Ghostty, Neovide, mpv, VS Code and Herdr |
| `Cmd+Shift+Space` | Show or hide the top bar |
| `Cmd+Ctrl+V` | Clipboard history |
| `Cmd+Ctrl+E` | Emojis |
| `Alt+Space` | Dictation on or off |
| `Alt+/` | Switch between English and Burmese typing |
| `Cmd+Ctrl+B` / `Cmd+Ctrl+D` | Bluetooth / display |
| `Cmd+Ctrl+Alt+N` / `Cmd+Ctrl+Alt+A` | Network / audio |

## Omarchy actions that moved

Their usual key does something else here, so they have a new one.

| Action | Key here | Usual key |
| --- | --- | --- |
| Power panel | `Cmd+Ctrl+Alt+P` | Cmd+Ctrl+P |
| Toggle menu | `Cmd+Ctrl+Alt+O` | Cmd+Ctrl+O |
| Hardware menu | `Cmd+Ctrl+Alt+H` | Cmd+Ctrl+H |
| No lock when idle | `Cmd+Ctrl+Alt+I` | Cmd+Ctrl+I |
| Network | `Cmd+Ctrl+Alt+N` | Cmd+Ctrl+N |
| Audio | `Cmd+Ctrl+Alt+A` | Cmd+Ctrl+A |
| Share | `Cmd+Ctrl+Alt+S` | Cmd+Ctrl+S |
| Tiled full screen | `Cmd+Ctrl+Shift+F` | Cmd+Ctrl+F |
| Scratchpad | `Cmd+Alt+Shift+S` | Cmd+S |
| Pop window out | `Cmd+Alt+Shift+O` | Cmd+O |
| Activity (btop) | `Cmd+Alt+Shift+T` | Cmd+Shift+T |
| Group windows | `Cmd+Ctrl+Alt+G` | Cmd+G |
| Window transparency | `Cmd+Ctrl+Alt+Backspace` | Cmd+Backspace |
| Passwords (needs 1Password) | `Cmd+Alt+/` | Cmd+Shift+/ |

## Changing a key

The files are in `hypr/`, see [Linux (Omarchy)](../README.md#linux-omarchy). Change
this page in the same commit.
