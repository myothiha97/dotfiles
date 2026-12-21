---
name: perf-review
description: Review all current uncommitted changes in this dotfiles repo (tmux, zsh, Ghostty, and the other configs) for performance, correctness, regressions, and drawbacks. Use when Codex or Claude Code is about to commit, after any config change or fix, or when the user asks to check safety, performance, or changes.
---

# Dotfiles Performance Review

Audit all current changes before they are committed. Confirm they keep the
shell, tmux, and terminal fast and stable, are correct for the installed tool
versions, and leave existing behavior unchanged unless the user asked for that
change.

## Read the current rules

Read `CLAUDE.md` at the repo root first (Codex: `AGENTS.md`, which points to
it). Its per-tool sections list the hot paths and the exact check commands.
Treat it as authoritative when this checklist differs from it.

## Gather every change

```bash
git -C ~/.dotfiles diff HEAD --stat
git -C ~/.dotfiles diff HEAD
git -C ~/.dotfiles ls-files --others --exclude-standard
```

Read the full diff of every changed file. Judge what each line adds to a hot
path, not only its stated intent.

## Audit each change

For every changed line, answer:

- **Performance:** does it add work to a hot path listed in `CLAUDE.md`? Name
  the trigger and how often it runs. Measure where `CLAUDE.md` gives a command
  (zsh startup time is required for any `zshrc` change).
- **Smoothness:** could it add lag, stutter, input delay, or flicker (redraws,
  rendering options, escape timing, key handling)? Any risk is an ISSUE unless
  the user already agreed to it.
- **Correctness:** does the option, flag, or syntax exist in the installed
  version? Check `tmux -V`, `zsh --version`, `ghostty +version` and the man
  page or docs. Do not trust memory.
- **Regressions:** does it shadow a key binding, override an option set
  elsewhere in the file, break an ordering rule, or change what a script in
  `tmux/` or a Ghostty keybind depends on? Grep for every option and key it
  touches.
- **Clean:** is it the smallest change, done the tool's documented way, with a
  short comment saying why? Flag workarounds, dead lines, and comments that no
  longer match.
- **Drawbacks:** any trade-off the user has not agreed to.

Do not flag one-time startup work that is already lazy or cheap, or keys
pressed rarely, unless the work itself is heavy.

## Verify

Run the checks from `CLAUDE.md` for each tool touched: the isolated tmux
server, `zsh -n` plus the startup timing loop, `ghostty +validate-config`, and
`bash -n` for scripts. Also run:

```bash
git -C ~/.dotfiles diff --check
```

Do not call a change safe only because it parses. Confirm the new behavior and
the existing behavior it could affect.

## Report

Keep it short:

```text
Dotfiles review: N changed file(s)

PASS

Performance: safe (zsh startup 0.05s -> 0.05s)
Correctness: verified on tmux 3.8
Regressions: none (checked: <bindings/options/scripts>)
Drawbacks: none
```

Or, when problems exist:

```text
Dotfiles review: N changed file(s)

ISSUES FOUND

<file>:<line> - <trigger and frequency or failure> -> <cost or impact> -> <cheapest fix>

Verdict: fix the above first
```
