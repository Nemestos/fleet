{ den, ... }:
{
  den.aspects.ghostty = {
    includes = [ den.aspects.nerd-font ];

    homeManager =
      { pkgs, ... }:
      {
        programs.ghostty = {
          enable = true;
          # nixpkgs only builds `ghostty` from source on Linux.
          package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;
          settings = {
            font-family = "Hack Nerd Font";
            # Nix updates it: the app cannot replace itself in the store.
            auto-update = "off";
          };
        };
      };
  };
}
