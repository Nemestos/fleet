{ config, inputs, ... }:
{
  imports = [ inputs.flake-parts.flakeModules.modules ];

  # The machines are Macs; Linux is there for CI's evaluation-only checks (see the test below).
  systems = [
    "aarch64-darwin"
    "x86_64-linux"
  ];

  flake.tests.flake = {
    # Lints and tests only evaluate: CI runs them on Linux, cheaper and sooner picked up than
    # macOS, which is left the host's build.
    "test Linux checks everything but the host's build" = {
      expr = builtins.attrNames config.flake.checks.x86_64-linux or { };
      expected = [
        "ccstatusline-render"
        "fleet-verify"
        "nix-unit"
        "treefmt"
      ];
    };
  };
}
