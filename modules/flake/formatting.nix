{ inputs, ... }:
{
  imports = [ inputs.treefmt-nix.flakeModule ];

  # Run by `nix fmt`, the pre-commit hook and `nix flake check` (offline, in the sandbox).
  # The hook keeps the devShell's copy: after a change, `nix develop -c true` before committing.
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
    typos = {
      enable = true;
      # Notes in French: typos rewrites French words into English ones.
      excludes = [ "docs/effect-migration/*" ];
    };
  };
  # Ciphertext and age keys: typos "fixes" them into files sops can no longer read.
  perSystem.treefmt.settings.excludes = [
    ".sops.yaml"
    "secrets/*"
  ];
}
