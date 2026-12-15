# Copy gitignored Claude rules into new worktrees

Found 2026-12-15. A git worktree has no gitignored files, so a workmux window
in `~/.dotfiles` lacks `CLAUDE.md`, `AGENTS.md`, `.claude/` and `.agents/`:
its Claude does not see the repo rules (change gate, perf checks, isolated
tmux tests).

Idea: add them to `files.copy` in `workmux/config.yaml` (globally, or a
`.workmux.yaml` per repo). Copies, not symlinks, so a worktree's Claude cannot
edit the main checkout's rules.
