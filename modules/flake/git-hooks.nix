# Pre-commit hook running the same treefmt configuration, installed by the devShell.
{ inputs, ... }:
{
  imports = [ inputs.git-hooks.flakeModule ];

  perSystem =
    { config, ... }:
    {
      pre-commit = {
        # `checks.treefmt` already covers this in `nix flake check`.
        check.enable = false;
        settings.hooks.treefmt = {
          enable = true;
          package = config.treefmt.build.wrapper;
        };
      };
    };
}
