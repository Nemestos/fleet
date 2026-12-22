{ lib, ... }:
{
  den.aspects.dock-app = app: {
    name = "dock-app(${app.name})";
    provides.to-hosts.darwin =
      { config, user, ... }:
      let
        homeManagerConfig = config.home-manager.users.${user.userName};
        applicationsDirectory = "${homeManagerConfig.home.homeDirectory}/${homeManagerConfig.targets.darwin.copyApps.directory}";
      in
      {
        system.defaults.dock.persistent-apps = lib.mkOrder app.position [
          "${applicationsDirectory}/${app.name}.app"
        ];
      };
  };
}
