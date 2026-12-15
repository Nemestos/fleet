{ inputs, ... }:
{
  imports = [ inputs.treefmt-nix.flakeModule ];

  # Run by `nix fmt`, the pre-commit hook and `nix flake check` (offline, in the sandbox).
  perSystem.treefmt.programs = {
    nixfmt.enable = true;
    deadnix.enable = true;
    statix.enable = true;
    # Reports only: its fixes turn a syntax error into a placeholder (`a = ;` → `a = expr;`).
    nixf-diagnose = {
      enable = true;
      autoFix = false;
    };
    actionlint.enable = true;
    typos.enable = true;
  };
}
