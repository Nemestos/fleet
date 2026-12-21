{
  den.aspects.ghostty.homeManager =
    { pkgs, ... }:
    {
      programs.ghostty = {
        enable = true;
        # nixpkgs only builds `ghostty` from source on Linux.
        package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;
        # Nix updates it: the app cannot replace itself in the store.
        settings.auto-update = "off";
      };
    };
}
