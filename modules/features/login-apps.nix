# Apps opened in the background at login; each app's feature adds itself (capso, codexbar).
{ lib, ... }:
{
  flake.modules.homeManager.login-apps =
    { config, ... }:
    {
      options.fleet.loginApps = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
        example.capso = "/Applications/Capso.app";
        description = ''
          Apps opened in the background at login, by name: a launchd agent each, declared here
          unlike the app's own "Launch at login" toggle.
        '';
      };

      config = {
        launchd.agents = lib.mapAttrs (_: app: {
          enable = true;
          # Listed as "sh" (wait4path wrapper): macOS ignores AssociatedBundleIdentifiers on Apple's /bin/sh.
          config = {
            ProgramArguments = [
              "/usr/bin/open"
              "-g"
              "-a"
              app
            ];
            RunAtLoad = true;
          };
        }) config.fleet.loginApps;

        fleet.checks = lib.mapAttrs' (
          name: _:
          lib.nameValuePair "${name}-agent-loaded" ''
            agent=$(/bin/launchctl print "gui/$(id -u)/org.nix-community.home.${name}")
            if ! /usr/bin/grep -Eq '^[[:space:]]+properties = .*runatload' <<<"$agent"; then
              echo "${name}'s agent is loaded but does not run at load"
              exit 1
            fi
          ''
        ) config.fleet.loginApps;
      };
    };
}
