# How the apps look: each app reads `fleet.style` and spells it its own way.
{ lib, ... }:
let
  # Nerd Font glyphs: powerline separators, the status line's icons.
  font = pkgs: pkgs.nerd-fonts.hack;
in
{
  flake.modules.darwin.style =
    { pkgs, ... }:
    {
      fonts.packages = [ (font pkgs) ];
    };

  flake.modules.homeManager.style =
    { config, pkgs, ... }:
    {
      options.fleet.style = {
        font = lib.mkOption {
          type = lib.types.str;
          default = "Hack Nerd Font";
          description = "Family of the monospace font the terminal and the editor use; the default is the one installed here.";
        };
        theme = lib.mkOption {
          type = lib.types.enum [ "gruvbox" ];
          default = "gruvbox";
          description = "Color theme; each app maps it to its own theme names, light or dark as macOS is where they have both.";
        };
      };

      config.fleet.checks = {
        # The very build the system installs: home-manager shares the system's pkgs.
        style-font-installed = ''
          if [ ! -e "/Library/Fonts/Nix Fonts/${baseNameOf (font pkgs)}" ]; then
            echo "not in /Library/Fonts/Nix Fonts: ${baseNameOf (font pkgs)}"
            exit 1
          fi
        '';
        # Relies on Spotlight's index: the family is named inside the font files, not by their paths.
        style-font-family = ''
          query=${lib.escapeShellArg "kMDItemFonts == '${config.fleet.style.font}'"}
          if [ -z "$(/usr/bin/mdfind -onlyin "/Library/Fonts/Nix Fonts" "$query")" ]; then
            echo "no font of the family ${config.fleet.style.font} in /Library/Fonts/Nix Fonts"
            exit 1
          fi
        '';
      };
    };
}
