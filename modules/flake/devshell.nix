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
          # Apple's git shim breaks inside Nix shells, and the hook installer needs git.
          pkgs.git
          pkgs.nh
          pkgs.nixd
          pkgs.nixfmt
          pkgs.statix
        ];
      };
    };
}
