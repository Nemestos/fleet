---
description: The worktree omp starts in, and how to merge from it
alwaysApply: true
---

Started in the main checkout, omp moves this session into its own worktree (`.omp/config.yml`):
`~/.omp/wt/…`, on a `wt/<date>` branch. That is the task's worktree: rename its branch
(`git branch -m <name>`), don't make another one with `wt`. If `.pre-commit-config.yaml` is
missing there, run `direnv allow && direnv exec . true` before committing.

This session cannot leave it, and its commands fail once it is deleted: merge with
`wt merge --no-squash --yes --no-remove`; omp removes the worktree on exit.
