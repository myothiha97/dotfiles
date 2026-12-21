#!/usr/bin/env python3
"""Give an agent the shared memory indexes at session start.

Claude Code loads its memory index into every session by itself. Other agents
(Codex, ...) do not, so their SessionStart hook runs this script. It prints the
global index (~/.agents/global/MEMORY.md) and the current project's index
(~/.agents/projects/<slug>/MEMORY.md) as a hook's additionalContext. The agent
then opens only the notes it needs, the same way Claude does.

The project is the session's folder, else its git root, else the nearest parent
folder that has memory. <slug> is the path with every non-alphanumeric
character replaced by "-" (see ~/.agents/AGENTS.md).

Usage: a SessionStart hook command. The hook's JSON input (with "cwd") comes on
stdin; with no input, the current folder is used. A session must never fail
because of memory, so any error prints nothing and exits 0.
"""

import json
import os
import re
import subprocess
import sys

STORE = os.path.expanduser("~/.agents")
# Claude Code also loads only the first 200 lines of an index.
MAX_LINES = 200


def slug(path):
    return re.sub(r"[^A-Za-z0-9]", "-", path)


def read_index(folder):
    """First MAX_LINES lines of folder/MEMORY.md, or None if it has none."""
    try:
        with open(os.path.join(folder, "MEMORY.md"), encoding="utf-8",
                  errors="replace") as f:
            lines = f.read().splitlines()
    except OSError:
        return None
    text = "\n".join(lines[:MAX_LINES]).strip()
    if len(lines) > MAX_LINES:
        text += f"\n(index cut at {MAX_LINES} lines; see the file for the rest)"
    return text or None


def git_root(cwd):
    try:
        out = subprocess.run(
            ["git", "-C", cwd, "rev-parse", "--show-toplevel"],
            capture_output=True, text=True, timeout=2,
        )
    except (OSError, subprocess.SubprocessError):
        return None
    return out.stdout.strip() if out.returncode == 0 else None


def project_folder(cwd, given=None):
    """The store folder of the session's project, or None. `given` is the path
    before symlinks were resolved, which is what an agent may have slugged."""
    candidates = [given, cwd, git_root(cwd)]
    parent = os.path.dirname(cwd)
    home = os.path.expanduser("~")
    # Parents up to (not including) home: home's memory is not a project's.
    while parent and parent != home and parent != os.path.dirname(parent):
        candidates.append(parent)
        parent = os.path.dirname(parent)
    for path in candidates:
        if path:
            folder = os.path.join(STORE, "projects", slug(path))
            if os.path.isfile(os.path.join(folder, "MEMORY.md")):
                return folder
    return None


def main():
    try:
        hook = json.load(sys.stdin) if not sys.stdin.isatty() else {}
    except ValueError:
        hook = {}
    given = hook.get("cwd") or os.getcwd()
    cwd = os.path.realpath(given)

    parts = []
    global_folder = os.path.join(STORE, "global")
    index = read_index(global_folder)
    if index:
        parts.append(f"## Global memory ({global_folder}/)\n\n{index}")
    folder = project_folder(cwd, given)
    index = read_index(folder) if folder else None
    if index:
        parts.append(f"## Project memory ({folder}/)\n\n{index}")
    if not parts:
        return

    context = (
        "# Shared agent memory\n\n"
        "These are the memory indexes from ~/.agents, loaded at session start. "
        "Each line points to one note in that folder: open only the notes the "
        "task needs. Memory can be stale: check a remembered file, flag or "
        "command still exists before relying on it. Save and update memory as "
        "~/.agents/AGENTS.md describes.\n\n" + "\n\n".join(parts)
    )
    print(json.dumps({
        "hookSpecificOutput": {
            "hookEventName": "SessionStart",
            "additionalContext": context,
        }
    }))


if __name__ == "__main__":
    try:
        main()
    except Exception:  # noqa: BLE001 - memory must never break a session
        pass
    sys.exit(0)
