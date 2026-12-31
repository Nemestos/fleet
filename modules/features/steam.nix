{
  den,
  inputs,
  lib,
  ...
}:
let
  steamLanguages.fr = "french";
in
{
  flake-file.inputs.steam-config-nix = {
    url = "github:different-name/steam-config-nix";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      flake-parts.follows = "flake-parts";
    };
  };

  den.aspects.steam = {
    includes = [
      (den.batteries.unfree [
        "steam"
        "steam-unwrapped"
      ])
    ];

    nixos =
      { config, pkgs, ... }:
      let
        language = lib.head (lib.splitString "_" config.i18n.defaultLocale);
      in
      {
        imports = [ inputs.steam-config-nix.nixosModules.default ];

        programs.steam = {
          enable = true;
          # Steam ignores the system's locale.
          package = pkgs.steam.override { extraArgs = "-language ${steamLanguages.${language}}"; };
          config = {
            enable = true;
            defaultCompatTool = pkgs.proton-cachyos-bin;
          };
        };
      };
  };
}
