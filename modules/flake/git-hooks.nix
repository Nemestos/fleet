{ inputs, ... }:
{
  imports = [ inputs.git-hooks.flakeModule ];

  perSystem =
    { config, ... }:
    {
      pre-commit = {
        check.enable = false; # `checks.treefmt` already runs treefmt
        settings.hooks = {
          treefmt = {
            enable = true;
            package = config.treefmt.build.wrapper;
          };
          # Not in treefmt: its zizmor module is marked broken on Darwin.
          zizmor = {
            enable = true;
            args = [ "--offline" ];
          };
          flake-checker = {
            enable = true;
            args = [ "--no-telemetry" ];
          };
        };
      };
    };
}
