{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config.flake.modules) darwin homeManager;

  features = [
    "nix"
    "fleet-switch"
    "owner"
    "security"
    "home-manager"
    "homebrew"
    "macos-defaults"
    "login-apps"
    "style"
    "fish"
    "ghostty"
    "zed"
    "ssh"
    "git"
    "gh"
    "firefox"
    "capso"
    "stremio"
    "obsidian"
    "claude-desktop"
    "one-password"
    "secrets"
    "coding-agents"
    "claude-code"
    "omp"
    "opencode"
    "socratic-tutor"
    "claude-statusline"
    "codexbar"
    "herdr"
    "worktrees"
    "verify"
  ];
  modulesOf = class: map (name: class.${name} or { });
  unknownIn = names: lib.filter (name: !(darwin ? ${name} || homeManager ? ${name})) names;
  unknown = unknownIn features;
in
{
  flake.modules.darwin.macbook =
    { config, ... }:
    {
      networking.hostName = "macbook";
      nixpkgs.hostPlatform = "aarch64-darwin";

      assertions = [
        {
          assertion = unknown == [ ];
          message = "macbook: unknown features ${toString unknown}";
        }
        # nix-darwin skips every cask while Homebrew is off.
        {
          assertion = config.homebrew.casks == [ ] || config.homebrew.enable;
          message = "macbook: casks need the homebrew feature: ${
            toString (lib.sort lib.lessThan (map (cask: cask.name) config.homebrew.casks))
          }";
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
    modules = modulesOf darwin features ++ [
      darwin.macbook
      { home-manager.sharedModules = modulesOf homeManager features; }
    ];
  };

  flake.checks.aarch64-darwin.macbook = config.flake.darwinConfigurations.macbook.system;

  flake.tests.macbook = {
    "test unknownIn keeps the names no feature publishes" = {
      expr = unknownIn [
        "nix"
        "bogus"
      ];
      expected = [ "bogus" ];
    };
  };
}
