# Each ../../pkgs/<name>.nix becomes `pkgs.<name>` (overlay) and a flake package.
{ config, lib, ... }:
let
  packagesFrom =
    pkgs:
    lib.packagesFromDirectoryRecursive {
      inherit (pkgs) callPackage;
      directory = ../../pkgs;
    };

  packagesFor =
    pkgs: packages:
    lib.filterAttrs (_: package: lib.meta.availableOn pkgs.stdenv.hostPlatform package) packages;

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
    let
      packages = packagesFor pkgs (packagesFrom pkgs);
    in
    {
      inherit packages;
      checks = checksFrom packages;
    };

  flake.modules.darwin.packages.nixpkgs.overlays = [ config.flake.overlays.default ];

  flake.tests.packages = {
    "test packagesFor keeps packages available on the host platform" = {
      expr =
        let
          pkgs.stdenv.hostPlatform.system = "x86_64-linux";
          packages = {
            linux.meta.platforms = [ "x86_64-linux" ];
            darwin.meta.platforms = [ "aarch64-darwin" ];
          };
        in
        lib.attrNames (packagesFor pkgs packages);
      expected = [ "linux" ];
    };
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
