# Parallel agents with workmux, replacing tmux-claude-hatch

Requested 2026-12-15, made by choice on request (change gate override).
Branch `feat/workmux`.

- workmux 0.1.288 (homebrew-core). Config `workmux/config.yaml`: nvim left,
  claude right at 35%, `.env*` copied, `status_format: false`, `nerdfont: true`
  (branch icon as window prefix, as in workmux's demo).
- prefix + i: `workmux dashboard` popup. prefix + u: unbound. Sidebar not bound
  (tmux hooks on window/session switches, 2 s polling, one process per window).
- Status icon read from `@workmux_status` in window-status-format.
- Claude hooks: ~0.2 s per call, on every prompt, tool call and stop, only in
  the Claude that runs them. Added by hand on 2026-12-15 to both accounts'
  `settings.json` (backups: `settings.json.bak-before-workmux`), Claude only:
  `workmux setup` targets every agent CLI it finds.
