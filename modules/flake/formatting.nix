{ inputs, ... }:
{
  imports = [ inputs.treefmt-nix.flakeModule ];

  # Run by `nix fmt`, the pre-commit hook and `nix flake check` (offline, in the sandbox).
  perSystem.treefmt.programs = {
    nixfmt.enable = true; # the official Nix style
    deadnix.enable = true; # unused bindings and arguments
    statix.enable = true; # anti-patterns
    # nixd's static analysis, the one nixpkgs CI runs. Reports only: its fixes include turning a
    # syntax error into a placeholder (`a = ;` → `a = expr;`).
    nixf-diagnose = {
      enable = true;
      autoFix = false;
    };
    actionlint.enable = true; # GitHub workflows: syntax, expressions, embedded shell
    typos.enable = true; # spelling, in code and docs
  };
}
