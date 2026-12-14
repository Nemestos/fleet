---
name: activate
description: Merge a finished fleet change into main and activate main on this Mac (fleet-switch, through nh and sudo) from Claude Code, which has no TTY for sudo. Use after a change is formatted, checked and committed in its worktree, to apply it and verify it on the machine.
---

# Activate the configuration

The machine is applied from the main checkout (`~/dev/fleet`) only, clean and on `main`: an
activation replaces the whole configuration, so one made from a worktree would revert what other
branches merged or activated (and uninstall their casks). `fleet-switch` (`features/nix.nix`)
enforces it and serializes activations with a lock.

Claude Code's Bash tool has no TTY, so `sudo` cannot prompt. Passwordless sudo was rejected
(security). Use an askpass program instead: Touch ID (`pam_tid`, from the `security` feature)
normally approves; the password dialog is the fallback. The user approves each run.

1. In the worktree: `nix fmt` and `nix flake check` pass, `nh darwin build` builds and its package
   diff shows what you expect, and the change is committed (AGENTS.md, Conventions).
2. Leave the worktree first (`ExitWorktree` with `action: "keep"`), since the merge deletes it,
   then merge into main: `wt -C <worktree path> merge --no-squash --yes`. It rebases on main,
   runs `nix flake check`, fast-forwards main (the main checkout follows), then removes the
   worktree and its branch: never pass `--no-remove`. If another session merged first, the rebase
   brings its work in: rebuild-check if it touched the same files.
3. Write the askpass script in the session's scratchpad (not in the repo):

   ```sh
   cat > "$SCRATCHPAD/askpass.sh" <<'EOF'
   #!/bin/sh
   osascript -e 'text returned of (display dialog "sudo password for fleet-switch" default answer "" with hidden answer with title "Claude Code")'
   EOF
   chmod +x "$SCRATCHPAD/askpass.sh"
   ```

4. Activate, with a long timeout (up to 10 minutes); nh passes `NH_SUDOOPTS` to sudo:
   `SUDO_ASKPASS="$SCRATCHPAD/askpass.sh" NH_SUDOOPTS=-A fleet-switch`
   It refuses if `~/dev/fleet` is not on main or has uncommitted changes: report that, don't
   clean up someone else's work there.
5. Verify the result on the machine, in a clean login shell for anything shell-related (see the
   `__HM_SESS_VARS_SOURCED` gotcha in AGENTS.md): the package is on the PATH, the setting is
   written, the app is installed. If it is wrong, fix it in a new worktree and go round again;
   `sudo darwin-rebuild --rollback` puts the previous generation back meanwhile.
