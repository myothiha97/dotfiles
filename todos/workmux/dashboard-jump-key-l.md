# `l` / `Ctrl+l` as extra "jump to agent" keys in the dashboard

Asked 2026-12-15. Only `Enter` jumps to the selected agent. workmux 0.1.288
has no setting to remap dashboard keys (`workmux config reference`, dashboard
section), so adding `l` needs a workmux change.

A tmux-level remap would catch `C-l` in every pane, not only the popup, and
break clear-screen and pane moves, so it is not an option.

Ideas: check newer releases for configurable keys; ask upstream for
vim-style `l` to jump (it already has `j`/`k`).

## 2026-12-17: built as a patched dashboard

On branch `feat/workmux-jump-keys`: `workmux/jump-keys.patch` (adds `l` /
`Ctrl+l` to both dashboard tabs, help rows, one unit test),
`workmux/build-jumpkeys.sh`, `workmux/dashboard.sh`, and `prefix + i` pointed
at the latter. See README, "workmux (parallel agents)".

Tested on an isolated server with a real client and fake `claude` panes: `l`,
`C-l`, `j l` and `Enter` jump; `h` and `l` typed in filter mode do not; a stale
build falls back to the plain dashboard and shows the rebuild message. The
unit test fails against the unpatched keymap (negative control).

Kept local, no upstream PR: `l` / `C-l` are a personal preference, not a
general need (decided 2026-12-17). Left: merge PR #21, then mark this done.
