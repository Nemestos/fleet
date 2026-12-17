{ inputs, ... }:
{
  imports = [ inputs.nix-unit.modules.flake.default ];

  perSystem =
    { pkgs, ... }:
    {
      nix-unit = {
        package = pkgs.nix-unit; # from the binary cache
        # llm-agents' `packages` evaluates every package's meta, and autolith's fetches at evaluation (numtide/llm-agents.nix#13800).
        allowNetwork = true;
        # Every input the check reads, passed from the store instead of fetched again.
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
            janestreet-agent-skills
            determinate
            llm-agents
            sops-nix
            ;
          "nix-homebrew/brew-src" = inputs.nix-homebrew.inputs.brew-src;
          "determinate/nix" = inputs.determinate.inputs.nix;
          "llm-agents/nixpkgs" = inputs.llm-agents.inputs.nixpkgs;
          "llm-agents/systems" = inputs.llm-agents.inputs.systems;
          "llm-agents/bun2nix" = inputs.llm-agents.inputs.bun2nix;
        };
      };
    };
}
