# `l` / `Ctrl+l` as extra "jump to agent" keys in the dashboard

Asked 2026-12-15. Only `Enter` jumps to the selected agent. workmux 0.1.288
has no setting to remap dashboard keys (`workmux config reference`, dashboard
section), so adding `l` needs a workmux change.

A tmux-level remap would catch `C-l` in every pane, not only the popup, and
break clear-screen and pane moves, so it is not an option.

Ideas: check newer releases for configurable keys; ask upstream for
vim-style `l` to jump (it already has `j`/`k`).
