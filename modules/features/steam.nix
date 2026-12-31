{
  den,
  inputs,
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
      { pkgs, ... }:
      {
        imports = [ inputs.steam-config-nix.nixosModules.default ];

        programs.steam = {
          enable = true;
          config = {
            enable = true;
            defaultCompatTool = pkgs.proton-cachyos-bin;
          };
        };
      };

    provides.to-users.provides.to-hosts.nixos =
      { pkgs, user, ... }:
      {
        # Steam ignores the system's locale.
        programs.steam.package = pkgs.steam.override {
          extraArgs = "-language ${steamLanguages.${user.language}}";
          # CachyOS advises against pre-caching with its Proton: https://wiki.cachyos.org/configuration/gaming/
          extraEnv.STEAM_ENABLE_SHADER_CACHE_MANAGEMENT = "0";
        };
      };
  };
}
