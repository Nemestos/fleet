{ den, ... }:
{
  den.aspects.ghostty = {
    includes = [
      (den.aspects.dock-app {
        name = "Ghostty";
        position = 2;
      })
    ];

    homeManager =
      { pkgs, ... }:
      {
        stylix.targets.ghostty.enable = true;

        programs.ghostty = {
          enable = true;
          # `pkgs.ghostty` does not support Darwin.
          package = if pkgs.stdenv.hostPlatform.isDarwin then pkgs.ghostty-bin else pkgs.ghostty;
          settings = {
            auto-update = "off";
            # Claude Code sends a queued message with this key; on Linux, Ghostty goes full screen.
            keybind = [ "ctrl+enter=unbind" ];
          };
        };
      };
  };
}
