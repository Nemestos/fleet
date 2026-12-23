{ den, ... }:
{
  den.aspects.discord = {
    includes = [
      (den.batteries.unfree [ "discord" ])
      (den.aspects.dock-app {
        name = "Discord";
        position = 4;
      })
    ];

    homeManager.programs.discord = {
      enable = true;
      # Otherwise the `Discord` wrapper replaces Home Manager's settings.json
      # link with a regular file, which blocks the next activation.
      settings.SKIP_MODULE_UPDATE = true;
    };
  };
}
