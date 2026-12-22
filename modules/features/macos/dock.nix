{
  den.aspects.macos.dock.darwin =
    { config, ... }:
    {
      system.defaults.dock = {
        autohide = true;
        autohide-delay = 0.0;
        autohide-time-modifier = 0.3;
        tilesize = 48;
        show-recents = false;
        minimize-to-application = true;
        mru-spaces = false;
        persistent-others = [ "${config.system.primaryUserHome}/Downloads" ];
      };
    };
}
