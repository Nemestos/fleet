{
  perSystem =
    { config, pkgs, ... }:
    {
      devShells.default = pkgs.mkShellNoCC {
        inherit (config.pre-commit) shellHook;
        packages = [
          config.treefmt.build.wrapper
          pkgs.convco
          pkgs.deadnix
          pkgs.nh
          pkgs.nixd
          pkgs.nixfmt
          pkgs.sops
          pkgs.statix
        ];
      };
    };
}
