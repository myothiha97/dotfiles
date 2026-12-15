# Jump file to file in the dashboard diff view by keyboard

Asked 2026-12-15. The diff view (`d` in the dashboard) only scrolls (`j`/`k`,
`Ctrl+d`/`Ctrl+u`); jumping to a file needs a mouse click in its Files list.
Patch mode (`a`) moves hunk by hunk. lazygit-style file navigation is missing
in workmux 0.1.288.

Workaround today: lazygit in the worktree, or `:DiffviewOpen` in the window's
nvim. Ideas: check newer releases; ask upstream for next/previous file keys.
