# Each ../../pkgs/<name>.nix becomes `pkgs.<name>` (overlay) and a flake package.
{ config, lib, ... }:
let
  packagesFrom =
    pkgs:
    lib.packagesFromDirectoryRecursive {
      inherit (pkgs) callPackage;
      directory = ../../pkgs;
    };

  # `nix flake check` builds checks, not packages: `passthru.tests` become `<package>-<test>`.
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
