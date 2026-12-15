{ inputs, ... }:
{
  imports = [ inputs.nix-unit.modules.flake.default ];

  perSystem =
    { pkgs, ... }:
    {
      nix-unit = {
        package = pkgs.nix-unit; # from the binary cache
        # The check evaluates offline, in the sandbox: every input it reads.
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
            claude-plugins-official
            ;
          "nix-homebrew/brew-src" = inputs.nix-homebrew.inputs.brew-src;
        };
      };
    };
}
