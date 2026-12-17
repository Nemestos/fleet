# Claude's desktop app, apart from the coding agent: swapping Claude Code keeps it. A cask: nixpkgs has none for macOS.
{ lib, ... }:
{
  flake.modules.darwin.claude-desktop = {
    homebrew.casks = [ "claude" ];
    system.defaults.dock.persistent-apps = lib.mkOrder 400 [ "/Applications/Claude.app" ];
  };
}
