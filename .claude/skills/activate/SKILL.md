---
name: activate
description: Activate the fleet configuration on this Mac (sudo darwin-rebuild switch) from Claude Code, which has no TTY for sudo. Use after a change is formatted and checked, to apply it and verify it on the machine.
---

# Activate the configuration

Claude Code's Bash tool has no TTY, so `sudo` cannot prompt. Passwordless sudo was rejected
(security). Use an askpass program instead: Touch ID (`pam_tid`, from the `security` feature)
normally approves; the password dialog is the fallback. The user approves each run.

1. Check first: `nix fmt` and `nix flake check` pass, and `git status` shows only what you mean
   to apply (another session may have work in progress here; activation applies the working tree).
2. Write the askpass script in the session's scratchpad (not in the repo):

   ```sh
   cat > "$SCRATCHPAD/askpass.sh" <<'EOF'
   #!/bin/sh
   osascript -e 'text returned of (display dialog "sudo password for darwin-rebuild (fleet)" default answer "" with hidden answer with title "Claude Code")'
   EOF
   chmod +x "$SCRATCHPAD/askpass.sh"
   ```

3. Activate from the repo root, with a long timeout (up to 10 minutes):
   `SUDO_ASKPASS="$SCRATCHPAD/askpass.sh" sudo -A darwin-rebuild switch --flake .`
4. Verify the result on the machine, in a clean login shell for anything shell-related (see the
   `__HM_SESS_VARS_SOURCED` gotcha in AGENTS.md): the package is on the PATH, the setting is
   written, the app is installed.
5. Commit only your paths (AGENTS.md, Gotchas).
