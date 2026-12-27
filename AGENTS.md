# AGENTS.md

## Safety first (above every other rule)

Safety comes before speed, convenience, features, and looks. When two options
compete, pick the safer one, even if it is slower, and say what is still
unverified. This covers config changes, tool upgrades, and reinstalls.

- **Before an upgrade:** read the release notes against this config (changed
  defaults, removed or renamed options, key encoding), run
  `ghostty +validate-config` or the tool's check, and know the rollback path.
- **After an upgrade or install:** verify it is intact, for example
  `codesign --verify --deep --strict /Applications/ghostty.app`, the version,
  and crash reports in `~/Library/Logs/DiagnosticReports`.
- **Security:** never weaken a protection (such as `clipboard-read = ask`) to
  fix something else, and do not stay on or roll back to a version with known
  security fixes missing unless the user agrees.

Rules for any change in this repo. tmux, zsh, and Ghostty run all day in every
pane and window, so a small mistake shows up as lag, a slow new shell, a broken
key, or UI flicker. Stability and speed come before features.

**Smoothness is a hard requirement.** The UI must stay smooth and responsive:
no lag, stutter, input delay, slow redraws, or flicker in typing, scrolling,
switching panes, windows, or sessions, or opening a new shell. Any change that
could affect performance or smoothness, even slightly, must be flagged to the
user before editing, with the expected impact. Proceed only if the change is
truly necessary (something is broken or blocking work) and the user agrees.
"Nicer" never justifies a smoothness risk.

These rules apply to every change, even a one-line fix. Do not wait to be asked
about performance, correctness, regressions, or drawbacks. Cover them every time.

## Change gate (apply first, to every request)

Before any work, decide whether the change should happen at all. The default
answer is **no**. This config is a tool for work, not the work itself.

**Go ahead only for:**

- Something broken: an error, a regression after an upgrade, a key or feature
  that stopped working.
- Friction that blocks or slows real work at least weekly, where the fix pays
  back its build and test time (usually about an hour) within a month.

**Defer everything else**, even when it would be nicer:

- New features, tools, or plugins.
- Colours, themes, status bar looks, spacing, borders, icons.
- New, moved, or rebound keys.
- Changing a default or option that works today.
- Minor, non-blocking annoyances, and speculative "might be useful" ideas.

**Before working, answer in one line each:** what real problem it solves, and
its cost vs payback. If either fails, defer it.

**To defer:** file it yourself. Create one file for the idea (a few lines) in
the matching `todos/<app>/` folder and add its row to `todos/README.md` (see
that file for the folders and status values). Then reply:

> This change is not blocking your work, so I have not made it. I added it to
> the backlog: `<path of the new todo file>`.

Do not edit the config for a deferred idea, and do not "just check" or measure
it either. Analysis is where the time goes.

**Exempt:** changes that only enforce these rules (this file, the
`perf-review` skill, the hook).

**Override:** if the user reads the deferral and still explicitly confirms,
proceed. First say in one line that it is a non-essential change made by
choice. One confirmation is enough; do not argue it again. Every other rule in
this file still applies.

## The bar for every change

1. **Performance and smoothness safe.** No new work on a hot path (listed per
   tool below), and nothing that could add lag, stutter, or flicker. State the
   cost before making the change, and measure it when you can. If there is any
   risk, stop and flag it first (see "Smoothness is a hard requirement" above).
2. **Correct.** Verify the option, flag, or syntax exists in the installed
   version (`tmux -V`, `zsh --version`, `ghostty +version`). Do not rely on memory.
3. **Clean and minimal.** Smallest change that solves the problem. Follow the
   tool's documented way, not a workaround. One short comment saying why, in the
   style of the file. No refactors of nearby code unless asked.
4. **No regressions.** Before editing, check what the change touches: existing
   bindings, options set earlier or later in the file, scripts that read it, and
   the other tools it talks to (Ghostty sends keys to tmux, tmux sends keys to
   nvim). Nothing that works today may change behavior unless the user agreed.
5. **No hidden drawbacks.** If a trade-off exists, stop and tell the user before
   editing. Do not add silent guards or workarounds the user cannot see.

## Workflow

- **Before:** read the target file and its comments (many settings carry long
  "why" comments, read them before changing that setting). State the plan: what
  changes, the perf cost, and what you checked for regressions.
- **During:** edit the file inside `~/.dotfiles`, not the symlink.
  `~/.zshrc` and `~/.tmux.conf` are symlinks here, and `sed -i` on a symlink
  replaces it with a regular file.
- **After:** run the checks below, then report in a few lines: what changed,
  perf impact, regressions checked, drawbacks (or "none").
- **Test every change before calling it done.** Lint or syntax checks are not
  enough. Run the real flow on an isolated server (`tmux -L test`, a real pty
  client when keys or popups matter): the fix itself, its edge cases, and a
  regression pass over the nearby behavior that worked before. Report what
  passed, what failed, and what could not be tested.
- **One concern per change.** Do not mix unrelated fixes, so each one can be
  reviewed and reverted alone.

## Fixing a problem

- Find the root cause before changing anything. Reproduce it, then prove the
  cause (for example, compare against tmux's built-in defaults). Tell the user
  the cause in one line before the fix.
- No guess fixes. If the cause is not proven, say so and ask before trying a
  change.
- Fix the cause, not the symptom, with the smallest change that does it.

## After a tool upgrade

When tmux, zsh, Ghostty, or another tool here gets a new version, read its
release notes or changelog for changed defaults and removed or renamed options.
Check that every option this repo sets still exists, and set explicitly any
default that this config relies on.

## Rollback

Every change must be easy to undo. Git covers the file, but some live state
does not revert on its own. Say how to undo it when it is not obvious:

- tmux: removing a line and reloading keeps the old value. Use
  `tmux set -gu <option>` or restart the server.
- zsh: open a new shell. Exported variables stay in already-open panes.
- Ghostty: Cmd keybinds need a full quit and reopen.

## Branches and commits

- A one-line fix can go on `main`. Anything bigger (a new feature, several
  lines, an upgrade fix) goes on a branch and merges after the user has used
  it for a while.
- Before any commit, run the `perf-review` skill
  (`.agents/skills/perf-review/`). Commit only on a PASS.
- Do not commit or push unless asked. Commit style: `type(scope): summary`,
  one line, for example `fix(tmux): drop underline on current window`.
- `AGENTS.md` (these rules) and `.agents/skills/` are committed, so every agent
  gets them from a fresh clone. This repo is public: keep personal details out
  of them. `CLAUDE.md` (only `@AGENTS.md`) and `.claude/` stay gitignored.

## tmux (`tmux/.tmux.conf`, `tmux/*.sh`)

Hot paths:

- `status-interval` and anything in `status-left` / `status-right`, which
  redraw every interval. No `#(shell command)` in the status line.
- Hooks on frequent events (`pane-focus-in`, `after-select-pane`, `window-*`).
- `run-shell` or scripts bound to keys pressed often. Prefer plain tmux commands
  and formats, which need no process fork.
- `escape-time`: keep it at 0 unless there is a proven issue (see its comment).

Checks:

- Test on an isolated server, never the live one first:
  `tmux -L test -f ~/.dotfiles/tmux/.tmux.conf new -d && tmux -L test show -g <option>; tmux -L test kill-server`
- See tmux's built-in defaults with `tmux -L probe -f /dev/null new -d` and
  `show -g` / `show -gw`. Defaults change between versions (3.8 changed
  `window-status-current-style` to `underscore`). After a tmux upgrade, compare
  defaults and set any style this config depends on explicitly.
- `tmux source-file ~/.tmux.conf` adds and overrides, but does not unset an
  option you removed. Removing a setting needs `set -gu <option>` or a server
  restart.
- Scripts: `bash -n` and `shellcheck` if installed.

## zsh (`zshrc`)

Hot paths:

- Startup, since every tmux pane and window starts a new shell. No subshells or
  slow commands at load time (for example `$(brew --prefix)`, which is why
  `HOMEBREW_PREFIX` is read instead). Lazy-load slow tools the way nvm is.
- `precmd`, `preexec`, `chpwd` hooks and prompt segments, which run on every command.

Checks:

- Syntax: `zsh -n ~/.dotfiles/zshrc`.
- Startup time before and after, several runs:
  `for i in {1..5}; do /usr/bin/time zsh -i -c exit; done` (baseline is about
  0.05s). Report the change.
- Order matters: `bindkey -e` stays above every other `bindkey` and plugin
  source; zsh-autocomplete owns `compinit`, so no `compinit` before it. Read
  the comments at the top of the file.
- A shell inside tmux inherits the tmux server's environment, which can hide a
  bug a fresh terminal would show. Check both when env or `PATH` changes.
- Secrets go in `~/.zshenv.local`, never in this repo.

## Ghostty (`ghostty/config`)

Hot paths:

- Rendering options (`background-opacity`, `background-blur`, `font-thicken`,
  shaders, window padding) cost GPU work on every frame. State the cost.
- Keybinds that send escape sequences to tmux and nvim. A change here can break
  a tmux binding or the session-switch keys.

Checks:

- `ghostty +validate-config` must print nothing.
- Read the comments on `font-thicken` and the session-switch keybinds before
  touching them.
- After changing a Cmd keybind, the user must quit and reopen Ghostty. A reload
  can keep the old macOS menu shortcut.

## lazygit (`lazygit/config.yml`)

Hot path:

- `git.diffRenderers` (`git.pagers` before lazygit 0.67): the pager (delta) runs once per diff shown, so every flag
  added there costs on every file or commit selected. Baseline 2026-10-16:
  ~30 ms per normal diff, ~140 ms for 4k lines.

Checks:

- delta must keep the diff text identical to plain `git diff`. Strip colours
  and diff the two (`perl -pe 's/\e\[[0-9;]*m//g'`); test the check against
  plain `delta` once, which must fail it.
- Test in an isolated tmux server (`tmux -L test`), `capture-pane -p -e`, and
  look for stray `\e]` sequences (the 2026-06-29 instability is unexplained).
- `|` (cycle pagers) does nothing with a single pager. Do not offer it as a
  way to compare views.
- Known limits and the open theme todo: README, "Syntax-coloured diffs".

## Other configs

yabai, skhd, karabiner, yazi, lazygit, and iina follow the same bar. Karabiner
and IINA rewrite their own files from their UI, so check `git status` after a
change made in the app. See `README.md` for layout, `notes.md` for known
issues, and `todos/` for deferred work. Update `README.md` when a change
affects documented behavior.
