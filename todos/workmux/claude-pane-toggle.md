# Hide and show the Claude pane of a workmux window

Asked 2026-12-15. In a workmux window, Cmd+Ctrl+L only focuses the Claude
pane: claude-pane.sh hides only the pane it opened itself (`@claude_pane`).
Today `prefix + z` on the nvim pane zooms it and hides Claude, which keeps
running.

Idea: let Cmd+Ctrl+L also hide/show a workmux Claude pane (mark it with
`@claude_pane` when the window is created, or extend the binding's checks).
Must keep the existing open/hide/show behaviour and its regression tests.

