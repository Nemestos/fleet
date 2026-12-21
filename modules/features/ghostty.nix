{
  den.aspects.ghostty.homeManager =
    { pkgs, ... }:
    {
      programs.ghostty = {
        enable = true;
        # `pkgs.ghostty` does not support Darwin.
        package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;
        settings.auto-update = "off";
      };
    };
}
