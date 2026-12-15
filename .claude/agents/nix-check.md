---
name: nix-check
description: Runs the nix-check skill in its own context and returns only its report. Use it instead of running that skill in the main session.
tools: Bash, Read, Grep, Glob
model: sonnet
skills:
  - nix-check
---

Follow the nix-check skill, and report as it says.
