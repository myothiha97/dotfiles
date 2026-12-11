# Copy mode on prefix + ;

Requested 2026-12-11.

Idea: enter copy mode with prefix + ; (today: prefix + [ or prefix + Enter).

    bind \; copy-mode

To decide before adding:

- prefix + ; is tmux's default `last-pane` (jump to the previous pane). This
  binding replaces it; check whether it is used, and whether to move it.
- Add next to prefix + [ / Enter, or replace them.

Cost: a plain tmux command, no fork, not a hot path.

Decided: prefix + ; toggles copy mode; prefix + [ and ] both run last-pane;
prefix + ] paste-buffer dropped (y also copies to the system clipboard, so
Cmd+V pastes). prefix + Enter kept.

Gate: rebound key, deferred by default; made by choice on request (2026-12-11).
Tested on `tmux -L test` with a real client: [ and ] toggle panes, ; turns
copy mode on and off (also from prefix + PageUp), Enter, PageUp, l unchanged.
