# Media center. Homebrew cask: nixpkgs only packages its Linux shell and its streaming service.
{
  flake.modules.darwin.stremio.homebrew.casks = [ "stremio" ];
}
