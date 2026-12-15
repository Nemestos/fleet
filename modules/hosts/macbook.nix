{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config.flake.modules) darwin homeManager;

  features = [
    "base"
    "nix"
    "packages"
    "owner"
    "security"
    "home-manager"
    "homebrew"
    "macos-defaults"
    "fonts"
    "fish"
    "ghostty"
    "zed"
    "ssh"
    "git"
    "gh"
    "firefox"
    "capso"
    "stremio"
    "one-password"
    "coding-agents"
    "claude-code"
    "omp"
    "claude-statusline"
    "codexbar"
    "worktrees"
    "verify"
  ];
  modulesOf = class: map (name: class.${name} or { }) features;
  unknownIn = names: lib.filter (name: !(darwin ? ${name} || homeManager ? ${name})) names;
  unknown = unknownIn features;
in
{
  flake.modules.darwin.macbook = {
    networking.hostName = "macbook";
    nixpkgs.hostPlatform = "aarch64-darwin";

    assertions = [
      {
        assertion = unknown == [ ];
        message = "macbook: unknown features ${toString unknown}";
      }
    ];

    # Do not change after the first activation.
    system.stateVersion = 6;
    home-manager.sharedModules = [
      {
        home.stateVersion = "26.11";
        # Two agents installed: the worktree shortcuts open this one.
        fleet.codingAgent.command = "claude";
      }
    ];
  };

  flake.darwinConfigurations.macbook = inputs.nix-darwin.lib.darwinSystem {
    modules = modulesOf darwin ++ [
      darwin.macbook
      { home-manager.sharedModules = modulesOf homeManager; }
    ];
  };

  flake.checks.aarch64-darwin.macbook = config.flake.darwinConfigurations.macbook.system;

  flake.tests.macbook = {
    "test a feature that does not exist is reported" = {
      expr = unknownIn [
        "base"
        "bogus"
      ];
      expected = [ "bogus" ];
    };
    "test every listed feature exists" = {
      expr = unknownIn features;
      expected = [ ];
    };
  };
}
