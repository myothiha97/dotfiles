# prefix + o from yazi does nothing when the remembered pane is gone

Found 2026-12-09 while testing the hatch popup change. Exists in the old
`tmux/yazi-session.sh` too, so it is not a regression of that change.

The "pane still exists" check uses `tmux display-message -p -t "$back" ''`.
In tmux 3.8 this exits 0 even for a missing pane (`%999`), so the check always
passes. `select-window -t "$back"` then fails, `set -e` stops the script, and
the `switch-client -l` fallback never runs. Result: you stay in yazi.

Idea: check with a command that fails on a missing target, for example
`tmux list-panes -t "$back" >/dev/null 2>&1`, or test `#{pane_id}` output is
non-empty. Reproduce with the R2 case of the isolated pty test
(remembered pane set to `%999`, then prefix + o).
