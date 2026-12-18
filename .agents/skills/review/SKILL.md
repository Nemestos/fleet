---
name: review
description: Review fleet's architecture against its own rules (SOLID as the README defines it, DRY, clean code, tests at the right level) and report what to change. Use after a structural change (a feature that touches others, a moved responsibility, a new abstraction) before merging it, or when asked to review or audit the repo.
---

# Review the architecture

Report; change nothing but the mutations below, each restored. Read the README ("SOLID, the Nix
way", "Packages", "Tests") and AGENTS.md, then the whole tree, or after a change its diff and every
file that reads or sets what it changed. Verify each finding in the code (`path:line`): no assumed finding.

1. **Dependencies**: AGENTS.md's structure rules: assertions seen firing (`failingWith`), shared
   lists each feature fills.
2. **Duplication**: one value, list or rule in two places (code, tests, README, AGENTS.md, skills,
   CI): keep it where it applies, a pointer elsewhere. Code repeated twice waits for the third;
   a fact or a comment does not: one fact, one place wins.
3. **Tests**: each at the level AGENTS.md gives; one that copies its subject, or checks a name
   nothing defines any more, goes. Mutate 5 changed lines (in an audit, the guard-rails): a value,
   a condition, a line removed; each must fail a test or a check, else the line is untested. A
   mutation only a `fleet.checks` kills: evaluate its text,
   `nix eval --raw .#darwinConfigurations.macbook.config.home-manager.users.<user>.fleet.checks.<name>`,
   run it read-only on the machine (it must pass), and confirm its condition reads the mutated setting.
4. **Responsibilities**: a file with several concerns splits; a feature too thin to stand alone
   joins its natural home.
5. **Docs**: the README follows AGENTS.md ("One fact, one place"); CLAUDE.md and AGENTS.md fit
   their shared budget (`modules/flake/agents.nix`) without repeats.
6. **Abstractions**: each one pays for itself now; over-engineering is a finding too.
7. **CI and hooks**: main's CI is green and recent (`gh run list -b main -L1`); a check only a
   local hook runs is skipped by outside changes (Dependabot).

Before reporting, a second pass, in a fresh subagent when the agent has them: give it the
findings, not your reasoning, and keep only those it confirms in the code. One round is enough.

Report findings ranked by impact, each with `path:line`, the problem, why it matters and a
concrete fix; "to do" (clear wins) apart from "to discuss" (trade-offs); five nits at most, an
uncapped list sends a review round after round; then what is already right, so nobody changes it.
