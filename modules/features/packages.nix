# Packages nixpkgs lacks: each file of ../../pkgs (`<name>.nix`, a callPackage function) becomes
# `pkgs.<name>`, through an overlay, so features use it like any nixpkgs package. The same set is
# exposed as flake packages: `nix run .#<name>` tries one out, `nix-update --flake <name>` bumps it.
{ config, lib, ... }:
let
  packagesFrom =
    pkgs:
    lib.packagesFromDirectoryRecursive {
      inherit (pkgs) callPackage;
      directory = ../../pkgs;
    };
in
{
  flake.overlays.default = final: _prev: packagesFrom final;

  perSystem =
    { pkgs, ... }:
    {
      packages = packagesFrom pkgs;
    };

  # home-manager shares these pkgs (useGlobalPkgs).
  flake.modules.darwin.packages.nixpkgs.overlays = [ config.flake.overlays.default ];
}
