# Terminal popup on prefix + u, without tmux-claude-hatch

Requested 2026-12-21, made by choice on request (change gate override).
Branch `feat/tmux-popup`.

- prefix + u toggles a floating shell per window: a hidden `popup-<window>`
  session (status off) attached by a tmux client inside a 90% rounded popup
  titled " Agent ", as hatch looked. Any agent can run in it.
- prefix + o from the popup closes it and shows yazi in the terminal; back
  reopens it. Restores the old hatch flow in yazi-session.sh.
- workmux tracks agents in it through its Claude hooks, like any pane.
- Cost: key-press scripts only; one `window-unlinked` hook (pure formats, once
  per closed window). No status line or frequent-hook work.
- prefix + i from the popup hides it and opens the dashboard on the terminal;
  a dashboard jump to a popup agent opens that popup in its window. Both go
  through popup.sh dashboard (no workmux patch).
- Known limits: README.md, "Terminal popup". Possible follow-up: session keys
  from inside the popup acting on the terminal (needs a client-session-changed
  hook).
