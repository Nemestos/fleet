{ den, lib, ... }:
let
  steamLanguages.fr = "french";
in
{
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
        programs.steam = {
          enable = true;
          # Steam ignores the system's locale.
          package = pkgs.steam.override { extraArgs = "-language ${steamLanguages.${language}}"; };
          extraCompatPackages = [ pkgs.proton-cachyos-bin ];
        };
      };
  };
}
