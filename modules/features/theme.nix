# One palette and one font for every application. Stylix themes each program that
# Home Manager enables, so application aspects set no colour or font.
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
        # Home Manager shares the host's nixpkgs, which it cannot overlay.
        overlays.enable = false;
        # Both inputs follow their development branch, whose version numbers
        # drift apart for a while around each release.
        enableReleaseChecks = false;
        # Unused, and relies on an option that Home Manager renamed.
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
