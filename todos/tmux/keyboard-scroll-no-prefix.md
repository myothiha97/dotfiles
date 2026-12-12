# Scroll back with the keyboard without the prefix

Requested 2026-12-11.

Idea: one key enters copy mode and scrolls up a page, and leaves copy mode
again at the bottom, the same way the mouse wheel does:

    bind -n S-PageUp copy-mode -eu
    bind -T copy-mode-vi S-PageDown send -X page-down

Today: prefix + [ (or prefix + PageUp), then scroll, then q. The mouse wheel
already scrolls without the prefix.

To check before adding:

- Ghostty's default `shift+page_up=adjust_selection:page_up` might catch the
  key before tmux. Test with and without a selection.
- Mac keyboards have no PageUp key: it is Shift+fn+Up.
- Do not use S-Up: Ghostty sends it for Cmd+Up (`super+up=csi:1;2A`).

Cost: a plain tmux command, no fork, not a hot path.

Gate: new key, deferred by default; made by choice on request (2026-12-11).
Tested on `tmux -L test` with a real client: enters, scrolls again, exits at
the bottom (Shift+PageDown scrolls back down); prefix + [ and prefix + PageUp
unchanged. Not tested in Ghostty. Outside tmux Ghostty keeps Cmd+PageUp/Down:
binding Shift+PageUp in Ghostty could swallow the key before tmux sees it.
