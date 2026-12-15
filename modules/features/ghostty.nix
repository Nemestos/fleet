{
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
