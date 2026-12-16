---
name: review
description: Review fleet's architecture against its own rules (SOLID as the README defines it, DRY, clean code, tests at the right level) and report what to change. Use after a structural change (a feature that touches others, a moved responsibility, a new abstraction) before merging it, or when asked to review or audit the repo.
---

# Review the architecture

Report; change nothing. Read the README ("SOLID, the Nix way", "Packages", "Tests") and
AGENTS.md, then the whole tree, or after a change its diff and every file that reads or sets what
it changed. Verify each finding in the code (`path:line`): no assumed finding.

1. **Dependencies**: a feature that works only beside another asserts it when nothing else would
   fail, and a test sees the assertion fire (`failingWith`, `modules/hosts/macbook-tests.nix`).
   A feature that knows another's paths or names lets that one contribute instead (the Dock tiles).
2. **Duplication**: one value, list or rule in two places (code, tests, README, AGENTS.md, skills,
   CI): keep it where it applies, a pointer elsewhere. A pattern seen twice waits for the third.
3. **Tests**: integration tests check what features add up to, or a trap; one that copies its
   subject, or checks a name nothing defines any more, goes.
4. **Responsibilities**: a file with several concerns splits; a feature too thin to stand alone
   joins its natural home.
5. **Docs**: the README follows AGENTS.md ("One fact, one place"); CLAUDE.md and AGENTS.md fit
   their shared budget (`modules/flake/agents.nix`) without repeats.
6. **Abstractions**: each one pays for itself now; over-engineering is a finding too.
7. **CI and hooks**: a check only a local hook runs is skipped by outside changes (Dependabot).

Report findings ranked by impact, each with `path:line`, the problem, why it matters and a
concrete fix; "to do" (clear wins) apart from "to discuss" (trade-offs); then what is already
right, so nobody changes it.
