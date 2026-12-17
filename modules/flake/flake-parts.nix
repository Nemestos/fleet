{ config, inputs, ... }:
{
  imports = [ inputs.flake-parts.flakeModules.modules ];

  # Linux: CI's evaluation-only checks, cheaper than macOS.
  systems = [
    "aarch64-darwin"
    "x86_64-linux"
  ];

  flake.tests.flake = {
    "test Linux checks what the Mac checks, but the hosts' builds" = {
      expr = builtins.attrNames config.flake.checks.x86_64-linux or { };
      expected = builtins.attrNames (
        removeAttrs config.flake.checks.aarch64-darwin (
          builtins.attrNames config.flake.darwinConfigurations
        )
      );
    };
  };
}
