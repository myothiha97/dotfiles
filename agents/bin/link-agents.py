#!/usr/bin/env python3
"""Link every AI agent on this machine to one shared set of rules, skills and memory.

The shared store is ~/.agents (see ../agents.json for the agent list). Rules and
settings come from ~/.dotfiles/agents (public); skills and memory live in
~/.agents itself (private). Each agent's own files become symlinks into it, so
there is no copying and nothing can drift apart:

    <agent home>/<rules file>               -> ~/.agents/AGENTS.md
    <agent home>/<skills dir>/<name>        -> ~/.agents/skills/<name>
    <agent home>/<file>                     -> ~/.agents/<path>  (agents.json "files")
    ~/.claude*/memory                       -> ~/.agents/global
    ~/.claude*/projects/<slug>/memory       -> ~/.agents/projects/<slug>

Agents are data, not code: add an entry to agents.json and run --all. An agent
whose home does not exist is skipped.

Modes:
    (hook)      reads a Claude SessionStart hook payload on stdin and links that
                session's project plus everything shared. Never fails the session:
                errors go to ~/.agents-backup/link-errors.log.
    --all       links every agent and every project memory known on disk.
    --check     changes nothing; lists every link that is missing or wrong and
                exits 1 if there is any. Run it after an agent or tool update.
    --dry-run   prints what --all would change, without changing it.

A real file or folder that a link would replace is kept: memory folders are
merged into the store, skill folders are moved into it (or set aside if they
differ), and anything else is moved to ~/.agents-backup/replaced/.
"""

import glob
import json
import os
import shutil
import sys
import time
import traceback
from pathlib import Path

HOME = Path.home()
CONFIG_FILE = Path(__file__).resolve().parent.parent / "agents.json"
BACKUPS = HOME / ".agents-backup"
# Old name of the store, kept as a link to it; never treat it as an agent home.
LEGACY_STORE = HOME / ".claude-memory"

ARGS = set(sys.argv[1:])
BATCH = bool(ARGS & {"--all", "--check", "--dry-run"})
CHECK = "--check" in ARGS
DRY_RUN = "--dry-run" in ARGS or CHECK
VERBOSE = BATCH or "--verbose" in ARGS

problems = []


def say(msg):
    if VERBOSE:
        print(msg)


def expand(path: str) -> Path:
    return Path(os.path.expanduser(path))


# Set by load_config(), called from main() so that a missing or broken
# agents.json is caught like any other error and never breaks a session start.
STORE = AGENTS = RULES = SKILLS = None


def load_config():
    global STORE, AGENTS, RULES, SKILLS
    config = json.loads(CONFIG_FILE.read_text(encoding="utf-8"))
    STORE = expand(config["store"])
    AGENTS = config["agents"]
    RULES = STORE / "AGENTS.md"
    SKILLS = STORE / "skills"


def homes(agent):
    """Every existing home folder for an agent (a glob allows several accounts)."""
    result = []
    for name in sorted(glob.glob(os.path.expanduser(agent["home"]))):
        path = Path(name)
        if path.is_symlink() or not path.is_dir():
            continue
        if path in (STORE, BACKUPS, LEGACY_STORE) or path.name.endswith("-backup"):
            continue
        markers = agent.get("markers")
        if markers and not any((path / m).exists() for m in markers):
            continue
        result.append(path)
    return result


def keep_path(*parts):
    """Where a replaced file or folder is kept, with a timestamp."""
    return BACKUPS.joinpath("replaced", *parts[:-1], f"{parts[-1]}-{int(time.time())}")


def report(what):
    if CHECK:
        problems.append(what)
    say(f"  {what}")


def link(target: Path, source: Path, keep: Path = None, merge_dir=False) -> int:
    """Make `target` a symlink to `source`, keeping whatever was there before.

    Returns 1 when something changed (or would change), else 0.
    """
    if target.is_symlink():
        if os.readlink(target) == str(source):
            return 0
        report(f"repoint {target} (was -> {os.readlink(target)})")
        if not DRY_RUN:
            target.unlink()
    elif target.is_dir() and merge_dir:
        report(f"merge {target} into {source}, then link (kept in {keep})")
        if not DRY_RUN:
            absorb_memory(target, source)
            # Only top-level notes are merged; keeping the whole folder means
            # anything else in it (subfolders) is never lost.
            keep.parent.mkdir(parents=True, exist_ok=True)
            shutil.move(str(target), str(keep))
    elif target.exists():
        report(f"replace {target} (kept in {keep})")
        if not DRY_RUN:
            keep.parent.mkdir(parents=True, exist_ok=True)
            shutil.move(str(target), str(keep))
    else:
        report(f"create {target}")

    if not DRY_RUN:
        if merge_dir:
            source.mkdir(parents=True, exist_ok=True)
        target.parent.mkdir(parents=True, exist_ok=True)
        target.symlink_to(source)
    return 1


def absorb_memory(real_dir: Path, shared_dir: Path):
    """Fold a real memory folder into the shared one without losing data."""
    shared_dir.mkdir(parents=True, exist_ok=True)
    for src in sorted(real_dir.iterdir()):
        if not src.is_file():
            continue
        dst = shared_dir / src.name
        if not dst.exists():
            shutil.copy2(src, dst)
        elif dst.read_bytes() != src.read_bytes():
            if src.name == "MEMORY.md":
                # union the index lines rather than clobbering either side
                have = dst.read_text(encoding="utf-8")
                lines = [l for l in src.read_text(encoding="utf-8").split("\n")
                         if l.strip() and l.strip() not in have]
                if lines:
                    dst.write_text(have.rstrip("\n") + "\n" + "\n".join(lines) + "\n",
                                   encoding="utf-8")
            else:
                conflict = shared_dir / f"{src.stem}.conflict-{int(time.time())}{src.suffix}"
                shutil.copy2(src, conflict)
                say(f"    ! {src.name} differed, kept as {conflict.name}")


def tree_bytes(root: Path):
    return {p.relative_to(root): p.read_bytes() for p in root.rglob("*")
            if p.is_file() and p.name != ".DS_Store"}


def absorb_skills(home: Path, agent):
    """Move real skill folders an agent created into the shared skills dir."""
    skills_dir = home / agent["skills"]
    if not skills_dir.is_dir():
        return
    own = set(agent.get("own_skills") or [])
    for src in sorted(skills_dir.iterdir()):
        if (src.name in own or src.name.startswith(".") or src.is_symlink()
                or not src.is_dir()):
            continue
        dst = SKILLS / src.name
        if not dst.exists():
            report(f"share skill {src} (move into {SKILLS})")
            if not DRY_RUN:
                shutil.move(str(src), str(dst))
        elif tree_bytes(src) == tree_bytes(dst):
            report(f"remove duplicate skill {src}")
            if not DRY_RUN:
                shutil.rmtree(src)
        else:
            keep = keep_path(home.name, "skills", src.name)
            report(f"skill {src} differs from the shared one (kept in {keep})")
            if not DRY_RUN:
                keep.parent.mkdir(parents=True, exist_ok=True)
                shutil.move(str(src), str(keep))


def link_agent(agent, slugs):
    changed = 0
    for home in homes(agent):
        say(f"{agent['name']}: {home}")
        if agent.get("rules"):
            changed += link(home / agent["rules"], RULES,
                            keep_path(home.name, agent["rules"]))
        if agent.get("skills"):
            if agent.get("absorb_skills"):
                absorb_skills(home, agent)
            own = set(agent.get("own_skills") or [])
            if SKILLS.is_dir():
                for skill in sorted(SKILLS.iterdir()):
                    if skill.is_dir() and skill.name not in own:
                        changed += link(home / agent["skills"] / skill.name, skill,
                                        keep_path(home.name, "skills", skill.name))
        for name, rel in (agent.get("files") or {}).items():
            changed += link(home / name, STORE / rel, keep_path(home.name, name))
        if agent.get("memory") == "claude":
            changed += link(home / "memory", STORE / "global",
                            keep_path(home.name, "memory"), merge_dir=True)
            for slug in slugs(home):
                changed += link(home / "projects" / slug / "memory",
                                STORE / "projects" / slug,
                                keep_path(home.name, "projects", slug, "memory"),
                                merge_dir=True)
    return changed


def all_slugs(home: Path):
    """Every project slug in the store or in this agent home."""
    found = set()
    for base in (STORE / "projects", home / "projects"):
        if base.is_dir():
            found.update(p.name for p in base.iterdir() if p.is_dir())
    return sorted(found)


def hook_slug():
    """This session's project slug, from a Claude SessionStart payload on stdin."""
    try:
        payload = json.load(sys.stdin)
    except Exception:
        return None
    tp = payload.get("transcript_path")
    if tp:
        return Path(tp).parent.name  # <home>/projects/<slug>/<session>.jsonl
    cwd = payload.get("cwd")
    return "".join(c if c.isalnum() else "-" for c in cwd) if cwd else None


def main():
    load_config()
    if not STORE.is_dir():
        # Without the store every link would dangle, and memory links would
        # create empty folders in its place. Change nothing.
        say(f"no store at {STORE}: nothing linked")
        if CHECK:
            sys.exit(1)
        return
    if BATCH:
        total = sum(link_agent(a, all_slugs) for a in AGENTS)
        if CHECK:
            for p in problems:
                print(f"PROBLEM  {p}")
            print("OK: every agent is linked" if not problems else
                  f"{len(problems)} problem(s); fix with: {sys.argv[0]} --all")
            sys.exit(1 if problems else 0)
        say(f"\n{total} link(s) {'would change' if DRY_RUN else 'created or repaired'}")
        return

    slug = hook_slug()
    for agent in AGENTS:
        link_agent(agent, lambda home: [slug] if slug else [])


if __name__ == "__main__":
    if BATCH:
        main()
    else:
        try:
            main()
        except Exception:
            # Never break a session start over this; leave a trace instead.
            BACKUPS.mkdir(parents=True, exist_ok=True)
            with open(BACKUPS / "link-errors.log", "a", encoding="utf-8") as log:
                log.write(f"--- {time.ctime()}\n{traceback.format_exc()}")
            sys.exit(0)
