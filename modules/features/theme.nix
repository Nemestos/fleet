{ inputs, ... }:
{
  flake-file.inputs.stylix = {
    url = "github:nix-community/stylix";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      flake-parts.follows = "flake-parts";
    };
  };

  den.aspects.theme.homeManager =
    { pkgs, ... }:
    {
      imports = [ inputs.stylix.homeModules.stylix ];

      stylix = {
        enable = true;
        base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-medium.yaml";
        polarity = "dark";
        # Incompatible with `home-manager.useGlobalPkgs`.
        overlays.enable = false;
        # Stylix lags behind Home Manager's version bump after each release.
        enableReleaseChecks = false;
        # Warns about an option that Home Manager renamed.
        targets.river.enable = false;

        fonts = {
          monospace = {
            package = pkgs.nerd-fonts.hack;
            name = "Hack Nerd Font";
          };
          sizes.terminal = 11;
        };
      };
    };
}
