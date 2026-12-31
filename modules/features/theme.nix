{ inputs, lib, ... }:
let
  palette = pkgs: {
    enable = true;
    base16Scheme = "${pkgs.base16-schemes}/share/themes/gruvbox-dark-medium.yaml";
    # The base16 port uses duller shades for comments and text than the original Gruvbox.
    override = {
      base03 = "928374";
      base05 = "ebdbb2";
      base06 = "fbf1c7";
      base07 = "f9f5d7";
    };
    polarity = "dark";
    # Incompatible with `home-manager.useGlobalPkgs`.
    overlays.enable = false;
    # Stylix lags behind the version bump of Home Manager and NixOS after each release.
    enableReleaseChecks = false;
    autoEnable = false;
  };
in
{
  flake-file.inputs.stylix = {
    url = "github:nix-community/stylix";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      flake-parts.follows = "flake-parts";
    };
  };

  den.aspects.theme = {
    provides.to-hosts = {
      darwin.system.defaults.NSGlobalDomain.AppleInterfaceStyle = "Dark";

      nixos =
        { pkgs, ... }:
        {
          imports = [ inputs.stylix.nixosModules.stylix ];

          stylix = palette pkgs // {
            homeManagerIntegration.autoImport = false;
            targets.console.enable = true;
          };
        };
    };

    homeManager =
      { pkgs, ... }:
      {
        imports = [ inputs.stylix.homeModules.stylix ];

        stylix = palette pkgs // {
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
            sizes = {
              # Stylix's default of 12 would exceed the 10 of Plasma's menus and title bars.
              applications = lib.mkIf pkgs.stdenv.hostPlatform.isLinux 10;
              # A multiple of 3: Stylix scales it by 4/3 on Darwin, and Ghostty's
              # text config warns on fractional values (stylix#1965).
              terminal = 12;
            };
          };
        };
      };
  };
}
