---
name: activate
description: Merge a finished fleet change into main, activate main on this Mac (fleet-switch, through nh and sudo, without a TTY), verify the result and push main. Use when a change is committed in its worktree and must reach the machine, or when asked to apply, rebuild or activate the configuration, even if the user only says the change is done or wants to try it.
---

# Activate the configuration

The machine is applied from the main checkout (`~/dev/fleet`) only, clean and on `main`
(AGENTS.md, Worktrees). `fleet-switch` (`features/fleet-switch.nix`) enforces it and serializes
activations with a lock.

An agent's shell has no TTY, so `sudo` cannot prompt. Passwordless sudo was rejected
(security). Use an askpass program instead: Touch ID (`pam_tid`, from the `security` feature)
normally approves; the password dialog is the fallback. The user approves each run.

1. In the worktree: the `nix-check` skill passed and the change is committed (AGENTS.md,
   Conventions).
2. Leave the worktree first (the merge deletes it: the session must not be working in it), then
   merge into main: `wt -C <worktree path> merge --no-squash --yes`. It rebases on main, runs
   `nix flake check`, fast-forwards main (the main checkout follows), then removes the worktree
   and its branch: never pass `--no-remove`. If another session merged first, the rebase brings
   its work in: rebuild-check if it touched the same files.
3. Write the askpass script outside the repo, in the user's `$TMPDIR`:

   ```sh
   cat > "$TMPDIR/fleet-askpass.sh" <<'EOF'
   #!/bin/sh
   osascript -e 'text returned of (display dialog "sudo password for fleet-switch" default answer "" with hidden answer with title "fleet")'
   EOF
   chmod +x "$TMPDIR/fleet-askpass.sh"
   ```

4. Activate, with a long timeout (up to 10 minutes); nh passes `NH_SUDOOPTS` to sudo:
   `SUDO_ASKPASS="$TMPDIR/fleet-askpass.sh" NH_SUDOOPTS=-A fleet-switch`
   It refuses if `~/dev/fleet` is not on main or has uncommitted changes: report that, don't
   clean up someone else's work there.
   `checkAppManagementPermission` denied: macOS asks the app the session runs in for App
   Management. In a Herdr terminal that is the bare herdr-core binary, by its store path (each
   update changes it), not Herdr.app: the user adds that path with + in Privacy & Security → App
   Management (`open "x-apple.systempreferences:com.apple.preference.security?Privacy_AppBundles"`).
5. Verify the result on the machine, in a clean login shell for anything shell-related (see the
   `home.sessionVariables` gotcha in AGENTS.md): the package is on the PATH, the setting is
   written, the app is installed. If it is wrong, fix it in a new worktree and go round again;
   `sudo darwin-rebuild --rollback` puts the previous generation back meanwhile.
6. Once verified, push main: `git -C ~/dev/fleet push`. CI and the weekly `flake.lock` pull
   request start from origin. A rejected push means origin moved: pull, then activate again before
   pushing.
7. Watch the CI run of the pushed commit until it ends, from `~/dev/fleet`:
   `gh run watch --exit-status "$(gh run list -c "$(git rev-parse main)" -w CI -L1 --json databaseId -q '.[0].databaseId')"`
   (an empty id means the run has not registered yet: list again). Red is not done: fix it in a
   new worktree and go round again.
