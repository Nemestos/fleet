# fleet: notes for coding agents

Declarative macOS configuration: Nix flake, nix-darwin, home-manager, dendritic pattern.
README.md explains the layout and the reasoning; this file holds what the code does not say.
When a session teaches you something non-obvious about this repo, add it here (one line, in
the right section) in the same commit.

## Commands

- `nix fmt`: format and lint (nixfmt, deadnix, statix, nixf-diagnose, actionlint, typos); fixes what it can.
- `nix flake check`: builds the host, runs the tests, checks formatting. Run it before every commit.
- Tests alone, one line each: `nix run --inputs-from . nixpkgs#nix-unit -- --flake .#tests.systems.aarch64-darwin`
  (`.#tests` runs them twice: as written, and as the check copies them). One check:
  `nix build .#checks.aarch64-darwin.<name> -L`.
- On the machine, after activating: `fleet-verify` (fleet-switch runs it).
- Build without activating: `nh darwin build .` (shows the package diff against the running system),
  or `nix build .#darwinConfigurations.macbook.system --no-link`.
- Read a resulting value: `nix eval .#darwinConfigurations.macbook.config.<option>`; home-manager:
  `nix eval .#darwinConfigurations.macbook.config.home-manager.users.<username>.<option>`.
- Activate: `fleet-switch` (the user's shortcut is `rebuild`). It applies the main checkout only,
  clean and on main, through nh, one activation at a time. It needs sudo: see CLAUDE.md for how an
  agent without a TTY does it.

## Look things up in the pinned sources, not from memory

Inputs follow nixpkgs-unstable and home-manager master: option names move. Check against the
versions in flake.lock:

- Source of an input: `nix flake archive --json | jq -r '.inputs["home-manager"].path'`, then read
  e.g. `modules/programs/<name>.nix` (nix-darwin: `modules/`, treefmt-nix: `programs/`,
  git-hooks: `modules/hooks.nix`).
- A package and its version: `nix eval --raw --inputs-from . nixpkgs#<attr>.version`.
- Try a tool without installing it: `nix run --inputs-from . nixpkgs#<attr> -- --help`.

## Gotchas

- Flakes only see files git knows about: `git add -N` a new file before building it.
- A new feature does nothing until its name is in the host's `features` list (`modules/hosts/`).
- Paths containing `/_` are not loaded by import-tree.
- A file's top-level `lib` (flake-parts) is nixpkgs' lib: `lib.hm` exists only in the `lib` a
  home-manager module receives. Helpers moved to the top-level `let` for tests must not use it.
- The nix-unit check evaluates the flake offline in the sandbox: a new input must be added to
  `nix-unit.inputs` (`modules/flake/tests.nix`), nested ones included (`"nix-homebrew/brew-src"`).
- Determinate Nix owns Nix (`nix.enable = false`): nix-darwin's `nix.*` options (gc, settings) do
  not apply. Nix itself is upgraded with `sudo determinate-nixd upgrade`.
- Homebrew `cleanup = "uninstall"`: a cask removed from the config is uninstalled at activation.
- Never change `system.stateVersion` or `home.stateVersion`.
- `defaults write … -dict-add k '{ a = 0; }'` stores every value as a string; pass an XML plist
  fragment (`<dict><key>a</key><false/></dict>`) to keep booleans and integers. Check with
  `plutil -extract <key path> xml1 -o - <plist>`.
- A sandboxed app (`codesign -d --entitlements - <app>` shows `app-sandbox`) keeps its
  preferences in `~/Library/Containers`, which macOS shields from the terminal: `defaults import`
  exits 0 but writes nothing. Only declare `targets.darwin.defaults` for non-sandboxed apps, and
  read the value back after activating.
- A shell started from an existing session inherits `__HM_SESS_VARS_SOURCED`, so new
  `home.sessionVariables` look missing. Check in a clean login shell:
  `env -i HOME=$HOME USER=$USER TERM=xterm PATH=/usr/bin:/bin /etc/profiles/per-user/$USER/bin/fish -l -i -c '…'`.
- Inside the devShell (direnv), `sed` is GNU sed; outside, BSD sed. Prefer the edit tools.
- zizmor (workflow security) runs in the pre-commit hook, not in treefmt (its treefmt-nix module is
  broken on Darwin). GitHub Actions are pinned to a commit hash with the version in a comment;
  Dependabot bumps them.
- An activation replaces the machine's whole configuration: one made from a branch reverts what
  others activated, and uninstalls their casks. Hence activation from main only (`fleet-switch`).
- Work in a worktree, never in the main checkout (`~/dev/fleet`): it stays clean on main, as
  `fleet-switch` needs. Stage only the paths you changed (`git add <paths>`), never `git add -A`.

## Conventions

- TDD: write the failing test first and run it (red: it must fail for the expected reason), then
  the code (green), then refactor with the tests passing. Unit: `flake.tests.<feature>` beside the
  code, on helpers in the file's top-level `let`; integration: `modules/hosts/macbook-tests.nix`;
  package: `passthru.tests`; on the machine: `fleet.checks.<feature>-<what>`. A test written
  against existing code must still be seen failing once (break the value, run, restore).
- Structure and package sources: README ("SOLID, the Nix way", "Packages"). A host lists features
  only; an app, even a single cask, is a feature. A feature that needs another one asserts it.
- Comments say why, not what. Docs and comments in English.
- Commit messages: `<feature or area>: <what changed>`, lowercase, body explaining why.
- Update README.md when a user-facing shortcut, feature or command changes.
- Done means: `nix fmt`, `nix flake check`, `nh darwin build`, committed, merged into main
  (`wt merge`), main activated, the result checked on the machine.

## Worktrees

`wt` (worktrunk) manages them, as siblings: `~/dev/fleet.<branch>`. `.config/wt.toml` runs
`direnv allow` in a new one, which also writes the gitignored `.pre-commit-config.yaml` the commit
hook needs. A worktree builds and checks; it is applied once merged, from main.
In a worktree, git-hooks.nix's reinstall prints `failed to open file …/.git/hooks/…: Not a
directory` (prek's uninstall, `.git` being a file there): harmless, the hook still installs in
the shared hooks directory.
