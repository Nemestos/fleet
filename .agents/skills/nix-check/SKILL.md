---
name: nix-check
description: Run fleet's checks in a worktree and report only the outcome — nix fmt, nix flake check, an all-systems evaluation, then nh darwin build and its package diff. Use after changing Nix code and before each commit; their logs are long, so run it in a subagent when the agent has them.
---

# Check a worktree

Check a fleet worktree (the path given, else the current directory) and report. Fix nothing,
commit nothing, and never activate (no `fleet-switch`, no sudo).

Run in order:

1. `nix fmt`, then `git status --short`: the files it changed.
2. `nix flake check` (a few minutes). On failure, find what failed: nix-unit prints ❌ with
   expected and got; a failed build names its derivation, whose log `nix log <drv>` prints.
3. `nix flake check --all-systems --no-build`: evaluate every system locally without building;
   the native check alone omits incompatible systems.
4. `nh darwin build .`: the package diff against the running system.

A step that cannot evaluate stops the run. The flake only sees files git knows about: when an
error says a file is missing, check `git status` for an untracked file and say so.

Report in at most 30 lines:

- one line per step, ✅ or ❌;
- each failure: the test or check name, expected and got, or the few error lines that explain it
  with `path:line`; never the whole log;
- the package diff: added, removed, version changes, one line each, or "no change";
- the files `nix fmt` changed.
