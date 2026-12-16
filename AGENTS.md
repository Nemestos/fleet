# fleet: notes for coding agents

Declarative macOS configuration: Nix flake, nix-darwin, home-manager, dendritic pattern.
README.md explains the layout and the reasoning; this file holds what the code does not say, and
what applies everywhere: a trap specific to one feature goes in a one-line comment beside its code.
When a session teaches you something non-obvious about this repo, add it in the right place, in
the same commit.

## Commands

- `nix fmt`: format and lint (nixfmt, deadnix, statix, nixf-diagnose, actionlint, typos); fixes what it can.
- `nix flake check`: host build, tests, formatting; run before every commit.
- Tests alone, one line each: `nix run --inputs-from . nixpkgs#nix-unit -- --flake .#tests.systems.aarch64-darwin`
  (`.#tests` runs them twice: as written, and as the check copies them). One check:
  `nix build .#checks.aarch64-darwin.<name> -L`.
- On the machine, after activating: `fleet-verify` (fleet-switch runs it).
- Build without activating: `nh darwin build .` (shows the package diff against the running system).
- Read a resulting value: `nix eval .#darwinConfigurations.macbook.config.<option>`; home-manager:
  `nix eval .#darwinConfigurations.macbook.config.home-manager.users.<username>.<option>`.
- Activate: `fleet-switch` (the user's shortcut is `rebuild`). It applies the main checkout only,
  clean and on main, through nh, one activation at a time. It needs sudo: the `activate` skill says how an
  agent without a TTY does it.

## Look things up in the pinned sources, not from memory

Inputs follow nixpkgs-unstable and home-manager master: option names move. The `nix-lookup`
skill reads options, versions, flags and the binary cache from the pinned inputs.

## Gotchas

- Flakes only see files git knows about: `git add -N` a new file before building it.
- Paths containing `/_` are not loaded by import-tree.
- macOS `nix flake check` omits Linux: add `--all-systems --no-build`.
- A file's top-level `lib` (flake-parts) is nixpkgs' lib: `lib.hm` exists only in the `lib` a
  home-manager module receives. Helpers moved to the top-level `let` for tests must not use it.
- The nix-unit check evaluates the flake offline in the sandbox: a new input must be added to
  `nix-unit.inputs` (`modules/flake/tests.nix`), nested ones included (`"nix-homebrew/brew-src"`).
- Determinate Nix owns Nix (`nix.enable = false`): nix-darwin's `nix.*` options do not apply.
- Homebrew `cleanup = "uninstall"`: a cask removed from the config is uninstalled at activation.
- Never change `system.stateVersion` or `home.stateVersion`.
- `builtins.fromJSON` refuses text that names a store path: in a test,
  `builtins.unsafeDiscardStringContext` first.
- `targets.darwin.defaults` silently writes nothing for a sandboxed app (`app-sandbox` in
  `codesign -d --entitlements - <app>`): read the value back after activating.
- New `home.sessionVariables` show only in a clean login shell (see `fleet.checks.claude-code-context`).
- Inside the devShell (direnv), `sed` is GNU sed; outside, BSD sed. Prefer the edit tools.
- An activation replaces the machine's whole configuration: one made from a branch reverts what
  others activated, and uninstalls their casks. Hence activation from main only (`fleet-switch`).

## Conventions

- TDD: write the failing test first and run it (red: it must fail for the expected reason), then
  the code (green), then refactor with the tests passing. Unit: `flake.tests.<feature>` beside the
  code, on helpers in the file's top-level `let`; integration: `modules/hosts/macbook-tests.nix`;
  on the machine: `fleet.checks.<feature>-<what>`. A test written
  against existing code must still be seen failing once (break the value, run, restore).
- Structure and package sources: README ("SOLID, the Nix way", "Packages"). A host lists features
  only; an app, even a single cask, is a feature. A feature that needs another one asserts it;
  not for an option it sets: without it, the module system names the option and the file.
  No derivation of ours: the most current cached one (nixpkgs, a flake, a cask).
- Comments only where the code cannot say it: a trap, a constraint, a magic value. Never one that
  restates the line or the name. One line; the rest goes in the commit body. English.
- Commit messages: `<feature or area>: <what changed>`, lowercase, body explaining why.
- Update README.md when a user-facing shortcut, feature or command changes.
- Done means: `nix fmt`, `nix flake check`, `nh darwin build`, committed, merged into main
  (`wt merge`), main activated, the result checked on the machine, main pushed.

## Worktrees

Work in a worktree, never in the main checkout (`~/dev/fleet`), which stays clean on main for
`fleet-switch`. `wt` (worktrunk) makes them as siblings, `~/dev/fleet.<branch>`, with the devShell
ready (hooks in `features/worktrees.nix`). Stage only the paths you changed (`git add <paths>`), never `git add -A`.

## Agent files

For any coding agent, in `.agents/`: the skills (`skills/<name>/SKILL.md`, Agent Skills
format). An agent's own files (`.claude/`) only adapt them, as its feature adapts
`features/coding-agents.nix`. `git commit` formats and lints (pre-commit): on failure, fix and
commit again, never `--no-verify`. Without subagents, run the `nix-check` skill in the session.
