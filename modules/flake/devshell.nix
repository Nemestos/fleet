{
  perSystem =
    { config, pkgs, ... }:
    {
      devShells.default = pkgs.mkShell {
        packages = [
          config.treefmt.build.wrapper
          pkgs.deadnix
          pkgs.nh
          pkgs.nixd
          pkgs.nixfmt
          pkgs.statix
        ];
      };
    };
}
