{
  flake.modules.darwin.ghostty =
    { config, lib, ... }:
    let
      home = config.home-manager.users.${config.system.primaryUser};
    in
    {
      system.defaults.dock.persistent-apps = lib.mkOrder 100 [
        "${home.home.homeDirectory}/${home.targets.darwin.copyApps.directory}/Ghostty.app"
      ];
    };

  flake.modules.homeManager.ghostty =
    { config, pkgs, ... }:
    let
      themes.gruvbox = "light:Gruvbox Light,dark:Gruvbox Dark";
    in
    {
      programs.ghostty = {
        enable = true;
        package = pkgs.ghostty-bin;
        settings = {
          theme = themes.${config.fleet.style.theme};
          font-family = config.fleet.style.font;
          font-size = 14;
          # The right one keeps typing ~ (Option+N) and accents.
          macos-option-as-alt = "left";
          window-padding-x = 8;
          window-padding-y = 8;
        };
      };
    };
}
