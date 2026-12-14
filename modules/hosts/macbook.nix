{
  config,
  inputs,
  lib,
  ...
}:
let
  inherit (config.flake.modules) darwin homeManager;

  # Each feature contributes its nix-darwin and/or home-manager module.
  features = [
    "base"
    "nix"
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
    "one-password"
    "claude-code"
    "codexbar"
    "worktrees"
  ];
  modulesOf = class: map (name: class.${name} or { }) features;
  unknown = lib.filter (name: !(darwin ? ${name} || homeManager ? ${name})) features;
in
{
  flake.modules.darwin.macbook = {
    networking.hostName = "macbook";
    nixpkgs.hostPlatform = "aarch64-darwin";
    homebrew.casks = [
      "claude" # desktop app (Claude Code comes from nixpkgs)
      "stremio"
    ];

    # Do not change after the first activation.
    system.stateVersion = 6;
    home-manager.sharedModules = [ { home.stateVersion = "26.11"; } ];
  };

  flake.darwinConfigurations.macbook = inputs.nix-darwin.lib.darwinSystem {
    modules =
      lib.throwIf (unknown != [ ]) "macbook: unknown features ${toString unknown}" modulesOf darwin
      ++ [
        darwin.macbook
        { home-manager.sharedModules = modulesOf homeManager; }
      ];
  };

  flake.checks.aarch64-darwin.macbook = config.flake.darwinConfigurations.macbook.system;
}
