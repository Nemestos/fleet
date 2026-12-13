{ config, inputs, ... }:
let
  inherit (config.flake.meta) owner;
in
{
  flake.modules.darwin.homebrew = {
    imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

    # Homebrew itself, pinned by flake.lock; takes over an existing install, keeping its packages.
    nix-homebrew = {
      enable = true;
      user = owner.username;
      autoMigrate = true;
    };

    homebrew = {
      enable = true;
      # Undeclared casks are removed; `zap` would also delete their data.
      onActivation.cleanup = "uninstall";
      enableFishIntegration = true;
      enableZshIntegration = true;
    };
  };
}
