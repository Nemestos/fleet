---
name: new-feature
description: Add an app, tool or setting to the MacBook as a fleet feature, from the failing test to its activation. Use when asked to install, add or configure something on the Mac ("ajoute Raycast", "install jq", "set the Dock to…").
---

# Add a feature

Research the app first, from the main checkout: its install docs, releases, a Nix flake or
module upstream, the cache (`nix-lookup`). Some agents' worktree isolation refuses commands that
name git or a remote flake outside the worktree. Then work in a worktree (AGENTS.md). Pick the
name: the app's, lowercase (`raycast`).

1. **Source**: AGENTS.md's package rule, README's "Packages" for the sources: compare nixpkgs
   (`nix-lookup`: version, cache), a maintained flake with a binary cache (llm-agents.nix's
   packages: the `llmAgents` module argument, `features/nix.nix`), a Homebrew cask. If none
   has it, say so and propose upstreaming. A setting goes in the feature it belongs to, or
   `macos-defaults` for the system; an app's settings follow the README's order (module, store
   file, the app's overlay, activation last).
2. **Red**: the test first, at the level AGENTS.md (Conventions) gives, run and seen failing for
   the expected reason:
   - a cask: add it to `test the casks are exactly the declared apps`
     (`modules/hosts/macbook-tests.nix`); an integration test or an assertion (`failingWith`):
     in that file too;
   - a helper of the feature: `flake.tests.<name>` in its file.
   - a script's logic: a `<name>-selftest` check beside it (`fleet-switch.nix`).
3. **Green**: `modules/features/<name>.nix`, as `flake.modules.darwin.<name>` and/or
   `flake.modules.homeManager.<name>`. Model it on the closest feature: `stremio.nix` (a cask
   only), `codexbar.nix` (a cask, a login agent, settings applied), `gh.nix` (a home-manager
   program). Look option names up with `nix-lookup`, never from memory. Apply AGENTS.md's
   structure rules (an assertion; its own Dock tile: `persistent-apps = lib.mkOrder <position>
   [ app ]`, as `firefox.nix` does). Started at login: `fleet.loginApps`; font and theme:
   read `fleet.style`.
4. **Wire it**: `git add -N` the file (the flake ignores untracked files), and add the name to
   `features` in `modules/hosts/macbook.nix`: without it the feature does nothing.
5. **On the machine**: the `fleet.checks.<name>-<what>` AGENTS.md asks for (mind its gotchas).
   See it fail once on the machine (remove the setting, run `fleet-verify`, restore), and make
   sure nothing else can supply the value (see `omp-settings`).
6. **Docs**: README when the user gets a new shortcut, app or command (its first-run steps go
   under "After the first activation").
7. **Done**: the `nix-check` skill (in a subagent when the agent has them), commit
   (`<name>: <what>`, body: why), then the `activate` skill, and check the result on the machine.
