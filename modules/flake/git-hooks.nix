{ inputs, ... }:
{
  imports = [ inputs.git-hooks.flakeModule ];

  perSystem =
    { config, ... }:
    {
      pre-commit = {
        check.enable = false; # `checks.treefmt` already runs it
        settings.hooks.treefmt = {
          enable = true;
          package = config.treefmt.build.wrapper;
        };
      };
    };
}
