# Packages nixpkgs lacks, from ../../pkgs, as flake outputs: features read them with `withSystem`
# (the host's check builds them), and `nix run .#<name>` tries one out.
{
  perSystem =
    { pkgs, ... }:
    {
      packages.ccstatusline = pkgs.callPackage ../../pkgs/ccstatusline.nix { };
    };
}
