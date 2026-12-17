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
        # The top-level inputs from the store, not fetched again; nested ones are fetched (allowNetwork).
        inputs = removeAttrs inputs [ "self" ];
      };
    };
}
