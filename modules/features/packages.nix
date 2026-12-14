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

  # `nix flake check` builds checks, not packages: each package's `passthru.tests` become checks,
  # `<package>-<test>`.
  checksFrom = lib.concatMapAttrs (
    name: package:
    lib.mapAttrs' (test: lib.nameValuePair "${name}-${test}") (package.passthru.tests or { })
  );
in
{
  flake.overlays.default = final: _prev: packagesFrom final;

  perSystem =
    { pkgs, ... }:
    {
      packages = packagesFrom pkgs;
      checks = checksFrom (packagesFrom pkgs);
    };

  # home-manager shares these pkgs (useGlobalPkgs).
  flake.modules.darwin.packages.nixpkgs.overlays = [ config.flake.overlays.default ];

  flake.tests.packages = {
    "test each package test becomes a check named after both" = {
      expr = checksFrom {
        foo.passthru.tests = {
          render = "drv1";
          version = "drv2";
        };
        bar = { };
      };
      expected = {
        foo-render = "drv1";
        foo-version = "drv2";
      };
    };
  };
}
