{
  den.aspects.macos.dock.darwin =
    { config, ... }:
    let
      inherit (config.system) primaryUser primaryUserHome;
      homeManagerApps = "${primaryUserHome}/${
        config.home-manager.users.${primaryUser}.targets.darwin.copyApps.directory
      }";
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
          "/Applications/Nix Apps/Firefox.app"
          "${homeManagerApps}/Ghostty.app"
          "${homeManagerApps}/Zed.app"
        ];
        persistent-others = [ "${primaryUserHome}/Downloads" ];
      };
    };
}
