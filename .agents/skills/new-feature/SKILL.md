---
name: new-feature
description: Add an app, tool or setting to the MacBook as a fleet feature, from the failing test to its activation. Use when asked to install, add or configure something on the Mac ("ajoute Raycast", "install jq", "set the Dock to…").
---

# Add a feature

Research the app first, from the main checkout: its install docs, releases, a Nix flake or
module upstream, the cache (`nix-lookup`). Some agents' worktree isolation refuses commands that
name git or a remote flake outside the worktree. Then work in a worktree (AGENTS.md). Pick the
name: the app's, lowercase (`raycast`).

1. **Source** (README, "Packages"): an existing package, none preferred: compare nixpkgs
   (`nix-lookup`: version, cache), a maintained flake with a binary cache (a coding agent or its
   tools: llm-agents.nix), a Homebrew cask (an app nixpkgs packages badly on macOS, or that updates
   itself); take the most current one that is cached, configured through its module if any. Never a
   hand-written derivation: if none has it, say so and propose upstreaming. A setting goes in the
   feature it belongs to, or `macos-defaults` for the system; an app's settings follow the
   README's order (module, store file, the app's overlay, activation last).
2. **Red**: the test first, run and seen failing for the expected reason.
   - a cask: add it to `test the casks are exactly the declared apps`
     (`modules/hosts/macbook-tests.nix`);
   - what it adds up to with other features (a list they share, a value another reads), or an
     assertion (`failingWith`): an integration test there; a value it only writes needs none;
   - a helper of the feature: `flake.tests.<name>` in its file.
3. **Green**: `modules/features/<name>.nix`, as `flake.modules.darwin.<name>` and/or
   `flake.modules.homeManager.<name>`. Model it on the closest feature: `stremio.nix` (a cask
   only), `codexbar.nix` (a cask, a login agent, settings applied), `gh.nix` (a home-manager
   program). Look option names up with `nix-lookup`, never from memory. A feature that needs
   another one asserts it (AGENTS.md). An app in the Dock pins its own tile
   (`system.defaults.dock.persistent-apps = lib.mkOrder <position> [ app ]`, `firefox.nix`).
4. **Wire it**: `git add -N` the file (the flake ignores untracked files), and add the name to
   `features` in `modules/hosts/macbook.nix`: without it the feature does nothing.
5. **On the machine**: a `fleet.checks.<name>-<what>` for what evaluation cannot see (the app
   installed, a setting written). Known traps: `targets.darwin.defaults` writes nothing for a
   sandboxed app (`codesign -d --entitlements - <app>`); a new session variable shows only in a
   clean login shell (see `claude-code-context`). A check must fail when the setting is
   missing: see it fail once on the machine (remove the setting, run `fleet-verify`, restore), and
   make sure nothing else can supply the value (see `omp-settings`).
6. **Docs**: README when the user gets a new shortcut, app or command (its first-run steps go
   under "After the first activation").
7. **Done**: the `nix-check` skill (in a subagent when the agent has them), commit
   (`<name>: <what>`, body: why), then the `activate` skill, and check the result on the machine.
