# Ghostty from nixpkgs (`ghostty-bin`, the official macOS build), configured by home-manager,
# which also validates the config on each change.
{ config, ... }:
{
  flake.modules.darwin.ghostty.home-manager.sharedModules = [
    config.flake.modules.homeManager.ghostty
  ];

  flake.modules.homeManager.ghostty =
    { pkgs, ... }:
    {
      programs.ghostty = {
        enable = true;
        package = pkgs.ghostty-bin;
        settings = {
          theme = "light:Gruvbox Light,dark:Gruvbox Dark"; # built-in, follows the macOS appearance
          font-size = 14;
          macos-option-as-alt = true;
          window-padding-x = 8;
          window-padding-y = 8;
        };
      };
    };
}
