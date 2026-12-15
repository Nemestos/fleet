---
name: nix-check
description: Run fleet's checks in a worktree and report only the outcome — nix fmt, nix flake check, then nh darwin build and its package diff. Use after changing Nix code and before each commit, in the background, instead of running them in the main session: their logs are long.
tools: Bash, Read, Grep, Glob
model: sonnet
skills: nix-check
---

Follow the nix-check skill, and report as it says.
