{
  perSystem =
    { config, pkgs, ... }:
    {
      devShells.default = pkgs.mkShellNoCC {
        shellHook = config.pre-commit.installationScript;
        packages = [
          config.treefmt.build.wrapper
          config.pre-commit.settings.package # CI runs a hook alone: `pre-commit run <hook>`
        ];
      };
    };
}
