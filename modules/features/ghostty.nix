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
          # Left Option only: the right one stays macOS's, which types ~ (Option+N), accents
          # and the other characters the layout puts behind Option.
          macos-option-as-alt = "left";
          window-padding-x = 8;
          window-padding-y = 8;
        };
      };
    };
}
