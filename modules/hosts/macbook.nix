# The MacBook: imports the features it wants. Adding a feature to this host = one line here.
{
  config,
  inputs,
  lib,
  ...
}:
{
  flake.modules.darwin.macbook = {
    networking.hostName = "macbook";
    nixpkgs.hostPlatform = "aarch64-darwin";

    homebrew = {
      enable = true;
      casks = [
        "claude"
        "stremio"
      ];
    };

    # Do not change after the first activation.
    system.stateVersion = 6;
    home-manager.sharedModules = [ { home.stateVersion = "26.11"; } ];
  };

  flake.darwinConfigurations.macbook = inputs.nix-darwin.lib.darwinSystem {
    modules = with config.flake.modules.darwin; [
      base
      nix
      owner
      security
      home-manager
      homebrew
      macos-defaults
      fish
      ghostty
      zed
      git
      firefox
      one-password
      claude-code
      macbook
    ];
  };

  # `nix flake check` builds the host.
  perSystem =
    { system, ... }:
    {
      checks = lib.optionalAttrs (system == "aarch64-darwin") {
        macbook = config.flake.darwinConfigurations.macbook.system;
      };
    };
}
