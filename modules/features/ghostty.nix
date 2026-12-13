# Ghostty from nixpkgs (`ghostty-bin`, the official macOS build), configured by home-manager,
# which also validates the config on each change.
{ config, ... }:
{
  flake.modules.darwin.ghostty.home-manager.sharedModules = [
    config.flake.modules.homeManager.ghostty
  ];

  flake.modules.homeManager.ghostty =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.ghostty = {
        enable = true;
        package = pkgs.ghostty-bin;
        settings = {
          # Start fish only when the fish feature is there.
          command = lib.mkIf config.programs.fish.enable (lib.getExe config.programs.fish.package);
          font-size = 14;
          macos-option-as-alt = true;
          window-padding-x = 8;
          window-padding-y = 8;
        };
      };
    };
}
