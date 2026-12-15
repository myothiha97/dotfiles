# Hide and show the Claude pane of a workmux window

Asked 2026-12-15. In a workmux window, Cmd+Ctrl+L only focuses the Claude
pane: claude-pane.sh hides only the pane it opened itself (`@claude_pane`).
Today `prefix + z` on the nvim pane zooms it and hides Claude, which keeps
running.

Idea: let Cmd+Ctrl+L also hide/show a workmux Claude pane (mark it with
`@claude_pane` when the window is created, or extend the binding's checks).
Must keep the existing open/hide/show behaviour and its regression tests.

Done 2026-12-15 on `feat/workmux`, made by choice on request: in a window with
`@workmux_token`, Cmd+Ctrl+L focuses Claude, hides it by zooming the pane
beside it, and shows it again; it never opens a claude-pane.sh pane there.
Other windows unchanged. Tested on `tmux -L test` with a real client.
