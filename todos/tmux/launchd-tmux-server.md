# Start the tmux server from launchd

Request (2026-12-13): after Cmd+Q, Ghostty should show no Dock dot or
"Running in Background", and tmux sessions must survive. Deferred by the user.

## Cause (proven)

- macOS groups processes by the app that started them (coalition). A tmux
  server started from a Ghostty shell stays in Ghostty's group (id 1183 seen)
  even after it daemonizes.
- macOS 27 shows an app as "Running in Background" while its group still has
  processes. Same for VS Code, Battle.net, etc. (macOS behaviour).
- Dock > "Stop Running in Background" stops the whole group, so it kills tmux.
  Cmd+Q alone does not: tested 2026-12-13, sessions survived a quit and reopen.
- Test: a server started by a LaunchAgent (own group) survived the Dock stop;
  one started from Ghostty died.

## Workaround today

After Cmd+Q, ignore the Dock entry and reopen Ghostty. Never use "Stop Running
in Background" on Ghostty.

## Fix plan (branch)

- `launchd/local.tmux.plist`, linked into `~/Library/LaunchAgents`: runs
  `/opt/homebrew/bin/tmux -D` (default socket, normal config), RunAtLoad,
  KeepAlive (a `kill-server` respawns outside Ghostty instead of the next `tm`
  starting it inside Ghostty again).
- Set PATH (homebrew) and LANG in the plist: `run-shell` scripts (fzf, session
  picker) and tpm use the server env.
- Cost: no hot path change; one job at login.
- Drawbacks: server stays up with zero sessions (`-D` turns exit-empty off);
  `kill-server` gives a fresh empty server; panes and the Claude pane get the
  LaunchAgent env, not the shell's (check nvm Node, CLAUDE_CONFIG_DIR);
  switching needs one tmux restart.
- Test on a separate socket first (picker, tpm, Claude popup and pane), then
  Cmd+Q and confirm no Dock dot.
- Undo: `launchctl bootout gui/$(id -u)/local.tmux`, remove the link.
- Does not survive a reboot. That needs resurrect/continuum (commented out in
  `tmux/.tmux.conf`), a separate change.
