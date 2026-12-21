{ inputs, ... }:
{
  imports = [ (inputs.treefmt-nix.flakeModule or { }) ];

  flake-file.inputs.treefmt-nix = {
    url = "github:numtide/treefmt-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  perSystem.treefmt = {
    projectRootFile = "flake.nix";
    # Generated and checked by flake-file.
    settings.global.excludes = [ "flake.nix" ];
    programs = {
      nixfmt.enable = true;
      deadnix.enable = true;
      statix.enable = true;
    };
  };
}
