# Nerd Font glyphs: powerline separators, the status line's icons.
let
  family = "Hack Nerd Font";
in
{
  flake.modules.darwin.fonts =
    { pkgs, ... }:
    {
      fonts.packages = [ pkgs.nerd-fonts.hack ];
    };

  flake.modules.homeManager.fonts =
    { pkgs, ... }:
    {
      programs.ghostty.settings.font-family = family;
      programs.zed-editor.userSettings = {
        buffer_font_family = family;
        terminal.font_family = family;
      };

      # The very build the system installs: home-manager shares the system's pkgs.
      fleet.checks.fonts-hack-installed = ''
        if [ ! -e "/Library/Fonts/Nix Fonts/${baseNameOf pkgs.nerd-fonts.hack}" ]; then
          echo "not in /Library/Fonts/Nix Fonts: ${baseNameOf pkgs.nerd-fonts.hack}"
          exit 1
        fi
      '';
    };
}
