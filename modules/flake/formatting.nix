{ inputs, ... }:
{
  imports = [ inputs.treefmt-nix.flakeModule ];

  # Run by `nix fmt`, the pre-commit hook and `nix flake check` (offline, in the sandbox).
  perSystem.treefmt.programs = {
    nixfmt.enable = true; # the official Nix style
    deadnix.enable = true; # unused bindings and arguments
    statix.enable = true; # anti-patterns
    nixf-diagnose.enable = true; # nixd's static analysis, the one nixpkgs CI runs
    actionlint.enable = true; # GitHub workflows: syntax, expressions, embedded shell
    typos.enable = true; # spelling, in code and docs
  };
}
