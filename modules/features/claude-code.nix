# Claude Code from nixpkgs, through home-manager's `programs.claude-code` module.
# The version is pinned by flake.lock (the nixpkgs package disables the built-in auto-updater):
# update with `nix flake update` + `rebuild`.
{ config, ... }:
{
  flake.modules.darwin.claude-code = {
    nixpkgs.config.allowUnfreePackages = [ "claude-code" ];
    home-manager.sharedModules = [ config.flake.modules.homeManager.claude-code ];
  };

  flake.modules.homeManager.claude-code.programs.claude-code.enable = true;
}
