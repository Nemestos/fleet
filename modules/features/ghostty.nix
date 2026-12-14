{
  flake.modules.homeManager.ghostty =
    { pkgs, ... }:
    {
      programs.ghostty = {
        enable = true;
        package = pkgs.ghostty-bin;
        settings = {
          theme = "light:Gruvbox Light,dark:Gruvbox Dark";
          font-family = "JetBrainsMono Nerd Font"; # from the fonts feature
          font-size = 14;
          macos-option-as-alt = true;
          window-padding-x = 8;
          window-padding-y = 8;
        };
      };
    };
}
