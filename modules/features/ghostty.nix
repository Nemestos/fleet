{ config, ... }:
let
  inherit (config.flake.meta) owner;
in
{
  flake.modules.darwin.ghostty =
    { config, lib, ... }:
    let
      home = config.home-manager.users.${owner.username};
    in
    {
      system.defaults.dock.persistent-apps = lib.mkOrder 100 [
        "${home.home.homeDirectory}/${home.targets.darwin.copyApps.directory}/Ghostty.app"
      ];
    };

  flake.modules.homeManager.ghostty =
    { pkgs, ... }:
    {
      programs.ghostty = {
        enable = true;
        package = pkgs.ghostty-bin;
        settings = {
          theme = "light:Gruvbox Light,dark:Gruvbox Dark";
          font-size = 14;
          # The right one keeps typing ~ (Option+N) and accents.
          macos-option-as-alt = "left";
          window-padding-x = 8;
          window-padding-y = 8;
        };
      };
    };
}
