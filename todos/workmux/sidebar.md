# workmux sidebar (persistent agent column)

Deferred 2026-12-15. `workmux sidebar` shows agent tiles on the left of every
window, as in the workmux demo. Not bound: while on it installs tmux hooks on
window/session switches and resize, polls every 2 s, and runs one ~15 MB
process per window. The dashboard (prefix + i) shows the same data with no
cost while closed.

Before binding a toggle: measure on `tmux -L test` (hook timing, CPU, lag when
switching windows), per CLAUDE.md's smoothness rule.
