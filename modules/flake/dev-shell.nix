# `nix develop` (or direnv): installs the git hook, provides the Nix language server.
{
  perSystem =
    { config, pkgs, ... }:
    {
      devShells.default = pkgs.mkShellNoCC {
        shellHook = config.pre-commit.installationScript;
        packages = [
          config.treefmt.build.wrapper
          pkgs.nixd
        ];
      };
    };
}
