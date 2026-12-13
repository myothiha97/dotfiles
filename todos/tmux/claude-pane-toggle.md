# Claude pane: hide and show with Cmd+Ctrl+L

Requested 2026-12-13. Today Cmd+Ctrl+L opens or focuses the Claude pane
(`tmux/claude-pane.sh`), but cannot hide it. Closing the pane ends Claude, so
reopening starts a fresh session.

## Idea

Pressing the key on the Claude pane hides it, pressing it again brings it back
with Claude still running:

- Hide: `break-pane -d` the pane into a hidden holding session (like the
  `claude-*` sessions tmux-claude-hatch uses, already filtered out by
  `list-sessions.sh`), and keep its id in `@claude_pane`.
- Show: `join-pane -fh -l 35%` it back on the right edge, then focus it.

## Things to solve first

- The layout restore hook in `claude-pane.sh` fires when the pane leaves the
  window and unsets `@claude_pane`. Hide must keep the id and re-save the
  layout on show.
- Where hidden panes live: one holding session, one window per source window.
- What happens when the source window closes while its Claude pane is hidden.
- Keep the key a pure format check where possible (no shell per press).

## Workarounds today

- prefix + u (hatch popup) and prefix + d to hide it: Claude keeps running.
- `claude --continue` or `/resume` in a new pane brings back the conversation.

Gate: new feature, workarounds exist; deferred 2026-12-13, then made by
choice on request the same day. Built as described; see README "Claude pane".
