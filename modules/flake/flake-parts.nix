{ config, inputs, ... }:
{
  imports = [ inputs.flake-parts.flakeModules.modules ];

  # Linux: CI's evaluation-only checks, cheaper than macOS.
  systems = [
    "aarch64-darwin"
    "x86_64-linux"
  ];

  flake.tests.flake = {
    "test Linux checks everything but the host's build" = {
      expr = builtins.attrNames config.flake.checks.x86_64-linux or { };
      expected = [
        "fleet-switch-selftest"
        "fleet-verify-selftest"
        "homebrew-casks-installed-selftest"
        "macos-dock-apps-selftest"
        "nix-unit"
        "treefmt"
      ];
    };
  };
}
