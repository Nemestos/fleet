# Installed into .git/hooks by the devshell.
{ inputs, ... }:
{
  imports = [ (inputs.git-hooks.flakeModule or { }) ];

  flake-file.inputs.git-hooks = {
    url = "github:cachix/git-hooks.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  perSystem.pre-commit = {
    # `checks.treefmt` already covers the files, and the other hook needs a commit message.
    check.enable = false;
    settings.hooks = {
      treefmt.enable = true;
      # Conventional Commits.
      convco.enable = true;
    };
  };
}
