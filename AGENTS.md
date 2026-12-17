# fleet: notes for coding agents

Declarative macOS configuration: Nix flake, nix-darwin, home-manager, dendritic pattern.
README.md explains the layout and the reasoning; this file holds what the code does not say, and
what applies everywhere: a trap specific to one feature goes in a one-line comment beside its code.
When a session teaches you something non-obvious about this repo, add it in the right place, in
the same commit.

## Commands

- `nix fmt`: format and lint (`modules/flake/formatting.nix`); fixes what it can.
- `nix flake check`: host build, tests, formatting; run before every commit.
- Tests alone, one line each: `nix run --inputs-from . nixpkgs#nix-unit -- --flake .#tests.systems.aarch64-darwin`
  (`.#tests` runs them twice: as written, and as the check copies them). One check:
  `nix build .#checks.aarch64-darwin.<name> -L`.
- Build without activating: `nh darwin build .` (shows the package diff against the running system).
- Options, versions, flags, the cache, values: the `nix-lookup` skill reads the pinned inputs; never
  from memory (nixpkgs-unstable and home-manager master move names). Activate: the `activate` skill.

## Gotchas

- Flakes only see files git knows about: `git add -N` a new file before building it.
- macOS `nix flake check` omits Linux: add `--all-systems --no-build`.
- A file's top-level `lib` (flake-parts) is nixpkgs' lib: `lib.hm` exists only in the `lib` a
  home-manager module receives. Helpers moved to the top-level `let` for tests must not use it.
- The nix-unit check evaluates the flake in a build, from `nix-unit.inputs` (`modules/flake/tests.nix`):
  add a new input there, nested ones included (`"nix-homebrew/brew-src"`). It has the network
  (`allowNetwork`), but the Mac's store may already hold a fetch that CI must download.
- Determinate Nix owns Nix (`nix.enable = false`): nix-darwin's `nix.*` options do not apply.
- Never change `system.stateVersion` or `home.stateVersion`.
- `builtins.fromJSON` refuses text that names a store path: in a test,
  `builtins.unsafeDiscardStringContext` first.
- `targets.darwin.defaults` silently writes nothing for a sandboxed app (`app-sandbox` in
  `codesign -d --entitlements - <app>`): read the value back after activating.
- New `home.sessionVariables` show only in a clean login shell (see `fleet.checks.claude-code-context`).
- Inside the devShell (direnv), `sed` is GNU sed; outside, BSD sed. Prefer the edit tools.

## Conventions

- TDD: write the failing test first and run it (red: it fails for the expected reason), then the
  code (green), then refactor. Red holds when mutating each line you add fails a test: a name added
  to a snapshot tests the name, not what it names. A test of existing code is still seen failing once.
- Tests. Unit: `flake.tests.<feature>`, on helpers in the file's top-level `let`; a script's logic
  (machine check, wrapper): a `<name>-selftest` check, built. Integration
  (`modules/hosts/macbook-tests.nix`): what features add up to, or a trap evaluation hides, never a
  value one file writes as is. On the machine, `fleet.checks.<feature>-<what>`: what evaluation
  cannot see. A setting whose loss would go unnoticed (guard-rail, security, destructive mode) gets
  a check of its effect there, else the nearest build or evaluation test (homebrew's cleanup).
- Structure (why: README, "SOLID, the Nix way"): a host lists features only; an app, even a single
  cask, is a feature. A shared list (Dock tiles, `fleet.loginApps`) is filled by each feature, never
  by one that knows the others. A feature that needs another asserts it when nothing else would
  fail (no option missing), tested with `failingWith`.
- No package of our own (a wrapper or a script is not one): the most current cached one (nixpkgs,
  a flake, a cask: README, "Packages").
- One fact, one place: elsewhere, a pointer. The README gives what the user types or sees
  (shortcuts, schedules), updated with it, and for the rest what and in which file, not the values.
  The owner's account and repository are named only in `meta/owner.nix` (tested).
- Comments only where the code cannot say it: a trap, a constraint, a magic value. Never one that
  restates the line or the name. One line; the rest goes in the commit body. English.
- Commit messages: `<feature or area>: <what changed>`, lowercase, body explaining why.
- Done means: the `nix-check` skill passes, committed, then the `activate` skill to its end (main
  merged, activated, checked on the machine, pushed, CI green). A structural change also passes `review`.

## Worktrees

Work in a worktree, never in the main checkout (`~/dev/fleet`): `fleet-switch` applies it, clean
and on main only (README, "Worktrees").
`wt` (worktrunk) makes them as siblings, `~/dev/fleet.<branch>`, with the devShell
ready (hooks in `features/worktrees.nix`). Stage only the paths you changed (`git add <paths>`), never `git add -A`.

## Agent files

For any coding agent, in `.agents/`: the skills (`skills/<name>/SKILL.md`, Agent Skills
format). An agent's own files (`.claude/`) only adapt them, as its feature adapts
`features/coding-agents.nix`. `git commit` formats and lints (pre-commit): on failure, fix and
commit again, never `--no-verify`.
