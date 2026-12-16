# yazi-session.sh still has tmux-claude-hatch popup code

Left on 2026-12-15 when workmux replaced tmux-claude-hatch (branch
`feat/workmux`). The scope then was the agent overview only.

`tmux/yazi-session.sh` still detects a hatch popup (`@claude_session_prefix`,
`is_popup_client`, `outer_client`), remembers it in `@yazi-return-hatch` and
reopens it through the plugin's `scripts/launch.sh`. With the plugin gone no
hatch popup exists, so that path never runs: it is dead code, not a bug.

Idea: delete the popup branch and its helpers, then rerun the yazi pty test
(prefix + o there and back, plus the R2 missing-pane case).

Done 2026-12-15 on `chore/yazi-drop-hatch-code`: popup branch, helpers and
`@yazi-return-hatch` removed. prefix + o tested on `tmux -L test` with a real
client, old and new script side by side: same result on every step.
