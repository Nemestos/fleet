{ lib, ... }:
let
  homeApplicationsDirectory =
    homeManagerConfig:
    "${homeManagerConfig.home.homeDirectory}/${homeManagerConfig.targets.darwin.copyApps.directory}";
in
{
  # Den drops all but one call if this function names its arguments in a pattern.
  den.aspects.dock-app =
    app:
    let
      systemWide = app.systemWide or false;
    in
    {
      name = "dock-app(${app.name})";

      provides.to-hosts.darwin =
        { config, user, ... }:
        let
          applicationsDirectory =
            if systemWide then
              "/Applications/Nix Apps"
            else
              homeApplicationsDirectory config.home-manager.users.${user.userName};
        in
        {
          system.defaults.dock.persistent-apps = lib.mkOrder app.position [
            "${applicationsDirectory}/${app.name}.app"
          ];
        };

      # nix-darwin restarts the Dock before Home Manager copies the applications,
      # so a new one would keep a question mark as its icon.
      homeManager =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          home.activation = lib.mkIf (pkgs.stdenv.hostPlatform.isDarwin && !systemWide) {
            "detectNewDockApp-${app.name}" = lib.hm.dag.entryBefore [ "copyApps" ] ''
              if [[ ! -d ${lib.escapeShellArg "${homeApplicationsDirectory config}/${app.name}.app"} ]]; then
                dockHasNewApp=1
              fi
            '';
            "restartDock-${app.name}" = lib.hm.dag.entryAfter [ "copyApps" ] ''
              if [[ -v dockHasNewApp ]]; then
                run /usr/bin/killall Dock || warnEcho "Could not restart the Dock."
                unset dockHasNewApp
              fi
            '';
          };
        };
    };
}
