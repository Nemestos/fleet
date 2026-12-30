{ inputs, ... }:
{
  flake-file.inputs.stylix = {
    url = "github:nix-community/stylix";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      flake-parts.follows = "flake-parts";
    };
  };

  den.aspects.theme.provides.to-hosts.darwin.system.defaults.NSGlobalDomain.AppleInterfaceStyle =
    "Dark";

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
        autoEnable = false;
        targets.font-packages.enable = true;

        fonts = {
          monospace = {
            package = pkgs.nerd-fonts.hack;
            name = "Hack Nerd Font";
          };
          sansSerif = {
            package = pkgs.ibm-plex.override { families = [ "sans" ]; };
            name = "IBM Plex Sans";
          };
          # A multiple of 3: Stylix scales it by 4/3 on Darwin, and Ghostty's
          # text config warns on fractional values (stylix#1965).
          sizes.terminal = 12;
        };
      };
    };
}
