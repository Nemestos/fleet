{ inputs, ... }:
{
  flake.modules.darwin.homebrew =
    { config, ... }:
    {
      imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

      # Homebrew itself, pinned by flake.lock; takes over an existing install, keeping its packages.
      nix-homebrew = {
        enable = true;
        user = config.system.primaryUser;
        autoMigrate = true;
      };

      homebrew = {
        enable = true;
        # Undeclared casks are removed; `zap` would also delete their data.
        onActivation.cleanup = "uninstall";
        enableFishIntegration = true;
        # Casks' commands on zsh's PATH too: Claude Code's Bash tool runs zsh, not fish.
        enableZshIntegration = true;
      };
    };

  # Activation runs `brew bundle`, whose failure for one cask does not stop the others.
  flake.modules.homeManager.homebrew =
    { lib, osConfig, ... }:
    {
      fleet.checks.homebrew-casks-installed = ''
        installed=$(${osConfig.homebrew.prefix}/bin/brew list --cask)
        missing=0
        for cask in ${lib.escapeShellArgs (map (cask: cask.name) osConfig.homebrew.casks)}; do
          if ! grep -qx "$cask" <<< "$installed"; then
            echo "not installed: $cask"
            missing=1
          fi
        done
        exit "$missing"
      '';
    };
}
