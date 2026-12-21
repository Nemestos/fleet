{ inputs, ... }:
{
  imports = [ (inputs.git-hooks.flakeModule or { }) ];

  flake-file.inputs.git-hooks = {
    url = "github:cachix/git-hooks.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  perSystem.pre-commit = {
    # Redundant with `checks.treefmt`; convco needs a commit message.
    check.enable = false;
    settings.hooks = {
      treefmt.enable = true;
      convco.enable = true;
    };
  };
}
