# Codex CLI: remaining gaps to match Claude Code

Written 2026-12-21, after the move to one shared setup in `~/.agents` (see
`agents/README.md`). Codex 0.179. Ordered by value. Each item says what "done"
means. Collected, not executed: triage it like any other todo.

## Already in sync (for reference)

- Global rules: `~/.codex/AGENTS.md` links to `~/.agents/AGENTS.md`.
- Project rules: the repo's `AGENTS.md` (converted repos only, see 3).
- Memory: `agents/bin/memory-context.py` runs as a Codex SessionStart hook and
  injects the global and project indexes (hook trusted 2026-12-21). Codex's own
  `memories` feature stays off, on purpose: one store for every agent.
- Shared skills: Codex reads `~/.agents/skills` itself.
- workmux: hooks in `agents/settings/codex/hooks.json`; `daemon_auto_start =
  false` in `~/.codex/config.toml` keeps one dashboard row per Codex.

## Gaps

1. **Confirm the memory hook in a real session.** The hook is trusted, but no
   Codex session has yet shown it sees the "Shared agent memory" section.
   Done means: a fresh Codex in ledgerflow, asked "From your loaded memory,
   what's the LedgerFlow status?", answers from the index without reading
   files. If it does not, check the SessionStart output format Codex expects
   (plain stdout vs `hookSpecificOutput.additionalContext`).

2. **superpowers plugin.** Installed in Claude, not in Codex. Plugins carry
   hooks and commands, so they cannot be shared through `~/.agents`.
   Done means: installed through Codex `/plugins`, and one of its skills
   (for example systematic-debugging) shows in Codex's skill list.

3. **Repos still on `CLAUDE.md` only.** Codex sees no project rules there:
   work repos (bp, cp), crux-landing-page, movie-mini-app, 99,
   my-turborepo-edition. Project memory still loads through the hook.
   Done means: each has `AGENTS.md` as the real file and `CLAUDE.md` =
   `@AGENTS.md` (work repos need the team's OK first, since they are shared),
   and any `.claude/skills` moved to `.agents/skills` with a link back.

4. **Claude plugins with no Codex counterpart yet.** Claude (personal) has
   context7, firebase, slack, asana, firecrawl, figma, the LSP plugins
   (typescript, gopls, rust-analyzer, lua), code-review, feature-dev,
   security-guidance and the `learn@synced` plugin. Codex has chrome-devtools,
   playwright, figma (not signed in), computer-use and its bundled plugins.
   Done means: a short list of the ones actually used weekly, each added to
   Codex as an MCP server or plugin, or marked "Claude only".

5. **Custom subagent.** `~/.claude/agents/code-quality-reviewer.md` is Claude
   only. Done means: check whether Codex 0.179 supports custom agent roles; if
   it does, move the definition to a shared place both read, else mark it
   Claude only.

6. **Codex config warnings.** Every start warns that `[features].multi_agent`
   is deprecated, and the figma MCP needs sign-in. Done means: `multi_agent`
   replaced as the warning says (`[agents]` / `multi_agent_v2`), figma signed
   in or removed, and `codex exec` starts with no warnings.

7. **Codex shows in the dashboard only after its first prompt.** Its
   SessionStart hook fires then; Claude registers at launch. A `codex` shell
   wrapper was declined on 2026-12-21 (small gain, depends on workmux
   internals). Reopen only if idle, unprompted Codex windows get lost.

8. **Per-agent settings that cannot be shared.** Permissions and auto mode,
   model and effort, and Claude's two accounts (prefix + Y) have no shared
   form. Codex has one account and its own approval and sandbox settings.
   Nothing to do unless a rule should apply to both; then write it in
   `~/.agents/AGENTS.md`, which both read.

9. **`ui-ux-pro-max` skill** points to a missing `scripts/search.py` (broken in
   every agent). Done means: script restored from its source, or the skill
   trimmed to what works.

## Not Codex, same setup

- opencode: rules are linked; skills and workmux hooks are not set up. Only
  worth doing if it gets real use.
