# agents: one workflow for every AI agent

Rules, skills and settings shared by every coding agent on this machine (Claude
Code, Codex, opencode, and any future one). Rules, settings and scripts live
here; skills and memory live in the private `~/.agents` repo. Each agent reaches them through
links, so a rule or skill is added once and every agent follows it.

## Layout

```
~/.dotfiles/agents/          this folder (public): config
  AGENTS.md                  global rules for every agent
  agents.json                which agent reads what (the list of agents)
  settings/<agent>/          per-agent files, e.g. Codex's workmux hooks
  bin/link-agents.py         makes and checks every link

~/.agents/                   private git repo: skills and memory, plus links
  AGENTS.md  settings  bin   -> ~/.dotfiles/agents/...
  skills/<name>/SKILL.md     shared skills
  global/                    global memory (index: MEMORY.md)
  projects/<slug>/           project memory; <slug> = path, non-alphanumerics as -
```

Memory and skills stay out of this public repo on purpose: memory holds
personal context, and some skills do too (or are third-party copies).

Each agent's own files are links into `~/.agents`:

| Agent | Rules | Skills | Memory |
| --- | --- | --- | --- |
| Claude Code (`~/.claude*`, both accounts) | `CLAUDE.md` -> `AGENTS.md` | one link per skill (its `synced/` stays its own) | its memory folders link to `~/.agents` |
| Codex (`~/.codex`) | `AGENTS.md` -> `AGENTS.md`; `hooks.json` -> `settings/codex/` | reads `~/.agents/skills` itself | a SessionStart hook (`bin/memory-context.py`) loads the indexes |
| opencode (`~/.config/opencode`) | `AGENTS.md` -> `AGENTS.md` | not set up yet | follows `AGENTS.md` |

In each project, `AGENTS.md` is the real rules file and `CLAUDE.md` only says
`@AGENTS.md`. Project skills live in `<repo>/.agents/skills/`, and
`.claude/skills` links to it.

## Daily use

- **New skill:** put it in `~/.agents/skills/<name>/` (or `<repo>/.agents/skills/` for one
  project). Every agent sees it; nothing to run. A skill Claude creates in its own
  folder is moved here at its next session start.
- **New rule:** edit `AGENTS.md` (global) or the project's `AGENTS.md`.
- **Check everything is linked** (after an agent update or a new machine):
  `~/.agents/bin/link-agents.py --check`, then `--all` to fix.
- Claude runs the linker at every session start (SessionStart hook in both
  accounts' `settings.json`), so its links repair themselves.

## Adding an agent

1. Add an entry to `agents.json`: its `home`, its global `rules` file name, and
   `skills` (its skills folder, or `null` if it reads `~/.agents/skills`). Use
   `files` for any other file it should share, stored under `settings/<agent>/`.
2. Run `~/.agents/bin/link-agents.py --dry-run`, then `--all`.
3. Check that it really loads them: ask it to quote the first heading of its
   global instructions and to list its skills.

An entry whose home does not exist is skipped, so an agent can be listed before
it is installed.

## Writing rules and skills

Write them tool-neutral: say what a step should achieve ("review the diff with
fresh-context reviewers, in parallel if you can"), not one agent's tool name.
An agent without that tool does the closest thing.

## Plugins

Plugins are each agent's own package format, so they are installed per agent:

- superpowers: Claude plugin, and in Codex through `/plugins` (official Codex
  marketplace).
- code-review, feature-dev, code-simplifier, frontend-design, the LSP plugins and
  the connector plugins (Slack, Asana, Figma, Firebase, ...): Claude only. Codex
  has its own code review and MCP servers (`~/.codex/config.toml`).

When a plugin's value is a skill, prefer copying that skill into `~/.agents/skills/` so
every agent gets it.

## Known limits

- `ui-ux-pro-max` calls `scripts/search.py`, which is not in the skill folder, so
  those steps fail in every agent.
- Each agent's own settings (permissions, MCP servers, model choice) are not
  shared; their formats differ.
- Codex hooks cost about 0.2 s per call, the same as Claude's workmux hooks.

## Undo

Backups from the 2026-12-21 migration: `~/agents-migration-backup-20261221.tgz`
and `~/.agents-backup/replaced/`. `~/.claude-memory` is a link to `~/.agents`
for anything that still uses the old path.
