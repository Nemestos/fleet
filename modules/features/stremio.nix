# Media center. Homebrew cask: nixpkgs only packages its Linux shell and its streaming service.
{ lib, ... }:
{
  flake.modules.darwin.stremio = {
    homebrew.casks = [ "stremio" ];
    system.defaults.dock.persistent-apps = lib.mkOrder 600 [ "/Applications/Stremio.app" ];
  };
}
