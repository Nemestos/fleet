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
          # Security audit of the GitHub workflows. Here rather than in treefmt, whose zizmor
          # module is marked broken on Darwin.
          zizmor = {
            enable = true;
            args = [ "--offline" ];
          };
          # nixpkgs input recent and from a supported branch.
          flake-checker = {
            enable = true;
            args = [ "--no-telemetry" ];
          };
        };
      };
    };
}
