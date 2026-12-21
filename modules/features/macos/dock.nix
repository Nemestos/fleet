{
  den.aspects.macos.dock.darwin =
    { config, ... }:
    let
      home = config.users.users.${config.system.primaryUser}.home;
    in
    {
      system.defaults.dock = {
        autohide = true;
        autohide-delay = 0.0;
        autohide-time-modifier = 0.3;
        tilesize = 48;
        show-recents = false;
        minimize-to-application = true;
        mru-spaces = false;
        persistent-apps = [
          "/Applications/Safari.app"
          "${home}/Applications/Home Manager Apps/Ghostty.app"
          "${home}/Applications/Home Manager Apps/Zed.app"
        ];
        persistent-others = [ "${home}/Downloads" ];
      };
    };
}
