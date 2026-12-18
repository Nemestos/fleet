---
name: new-feature
description: Add an app, tool or setting to the MacBook as a fleet feature, from the failing test to its activation. Use when asked to install, add or configure something on the Mac ("ajoute Raycast", "install jq", "set the Dock to…").
---

# Add a feature

The goal: `modules/features/<name>.nix` (the app's name, lowercase), installed from the best
source, tested at the level AGENTS.md gives, activated and seen working on the machine. AGENTS.md
holds the rules (TDD, structure, done); this holds what the repo does not show.

- **Research from the main checkout**, before the worktree: some agents' worktree isolation
  refuses commands that name git or a remote flake outside it.
- **Source**: README, "Packages", compares nixpkgs (`nix-lookup`: version, cache), a flake with a
  binary cache (llm-agents.nix: the `llmAgents` module argument, `features/nix.nix`) and a cask.
  None has it: say so and propose upstreaming. An app's settings follow the README's order
  (module, store file, the app's overlay, activation last); a system setting goes in
  `macos-defaults`.
- **Models**: `stremio.nix` (a cask only), `codexbar.nix` (a cask, a login agent, settings),
  `gh.nix` (a home-manager program); a Dock tile as `firefox.nix` does (`lib.mkOrder`); at login,
  `fleet.loginApps`; font and theme, `fleet.style`.
- **A cask**: its red test is its name in `test the casks are exactly the declared apps`
  (`modules/hosts/macbook-tests.nix`): losing one uninstalls the app.
- **Wiring**: `git add -N` the file, and its name in `features` (`modules/hosts/macbook.nix`):
  without it the feature does nothing, and every test still passes.
- **On the machine**: its `fleet.checks.<name>-<what>`, seen failing once (remove the setting, run
  `fleet-verify`, restore); make sure nothing else supplies the value (see `fleet.checks.omp-settings`).
- **README**: a new shortcut, app or command; first-run steps under "After the first activation".
