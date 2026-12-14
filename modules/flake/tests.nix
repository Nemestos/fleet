# nix-unit: each feature or host writes its tests next to its code, in `flake.tests.<name>`; they
# run in `nix flake check` (the `nix-unit` check), one result per test. Interactively:
# `nix run --inputs-from . nixpkgs#nix-unit -- --flake .#tests.systems.aarch64-darwin`.
{ inputs, ... }:
{
  imports = [ inputs.nix-unit.modules.flake.default ];

  perSystem =
    { pkgs, ... }:
    {
      nix-unit = {
        package = pkgs.nix-unit; # nixpkgs' build, from the binary cache
        # The check evaluates the flake in the sandbox: every input it reads, offline.
        inputs = {
          inherit (inputs)
            nixpkgs
            flake-parts
            import-tree
            nix-darwin
            nix-homebrew
            home-manager
            treefmt-nix
            git-hooks
            nix-unit
            ;
          "nix-homebrew/brew-src" = inputs.nix-homebrew.inputs.brew-src;
        };
      };
    };
}
