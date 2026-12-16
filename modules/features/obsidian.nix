# Notes. https://obsidian.md
# A cask: nixpkgs' build is not cached (unfree), and the app updates itself. The vault, its
# settings and plugins come from Obsidian Sync, which writes `.obsidian/`: none are declared here.
{ lib, ... }:
{
  flake.modules.darwin.obsidian = {
    homebrew.casks = [ "obsidian" ];
    system.defaults.dock.persistent-apps = lib.mkOrder 250 [ "/Applications/Obsidian.app" ];
  };
}
