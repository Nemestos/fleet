# Fleet

My machines, configured with Nix, [Den](https://den.denful.dev) and flake-parts. For now there is one: `macbook`, an Apple Silicon Mac managed by nix-darwin and Home Manager.

[AGENTS.md](AGENTS.md) covers the layout, the commands and the conventions.

## Daily use

```bash
nix flake check              # check the code and build the host
nix run .#macbook -- switch  # activate the configuration
```

With direnv, the development tools and git hooks load when you enter the directory. Run `direnv allow` once first.

If a `switch` breaks something, go back to the previous generation:

```bash
sudo darwin-rebuild --rollback
```

This does not restore application data, such as the Firefox profile.

## Reinstalling the MacBook

Before wiping the Mac, check that this repository is pushed and that `~/.config/sops/age/keys.txt` is saved somewhere else. Without that file, nothing in `secrets/` can be decrypted, including the SSH key.

1. Create the macOS account `nemestos`. Its uid must be 501, which the first account on a Mac gets; check with `id -u`.
2. Install [Determinate Nix](https://docs.determinate.systems).
3. Clone this repository into `~/fleet` over HTTPS. The SSH key only exists after the first `switch`.
4. Restore the age key to `~/.config/sops/age/keys.txt`, then run `chmod 600` on it.
5. In System Settings, under Privacy & Security, give the terminal **Full Disk Access** (for the Firefox profile) and **App Management** (for 1Password). Restart the terminal.
6. Quit Firefox and 1Password if they are open, then run `nix run .#macbook -- switch` from `~/fleet`.
7. Give Ghostty the same two permissions, since later `switch` commands run from it.
8. Finish by hand:
   - Install Claude Code with its [native installer](https://code.claude.com/docs/en/setup).
   - Connect OpenCode to the ChatGPT plan with `opencode auth login openai`.
   - Sign in to 1Password and turn off its automatic updates: each `switch` reinstalls the pinned version.
   - Sign in to Firefox Sync.
