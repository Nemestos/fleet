{ lib, ... }:
{
  # Den drops all but one call if this function names its arguments in a pattern.
  den.aspects.dock-app = app: {
    name = "dock-app(${app.name})";
    provides.to-hosts.darwin =
      { config, user, ... }:
      let
        homeManagerConfig = config.home-manager.users.${user.userName};
        applicationsDirectory =
          if app.systemWide or false then
            "/Applications/Nix Apps"
          else
            "${homeManagerConfig.home.homeDirectory}/${homeManagerConfig.targets.darwin.copyApps.directory}";
      in
      {
        system.defaults.dock.persistent-apps = lib.mkOrder app.position [
          "${applicationsDirectory}/${app.name}.app"
        ];
      };
  };
}
