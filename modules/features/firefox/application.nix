{ den, lib, ... }:
{
  den.aspects.firefox.application = {
    includes = [
      (den.batteries.unfree [ "firefox-bin-unwrapped" ])
      (den.aspects.dock-app {
        name = "Firefox";
        position = 1;
        systemWide = true;
      })
    ];

    # 1Password only trusts browsers signed by their vendor in /Applications,
    # where Home Manager does not install.
    provides.to-hosts.darwin =
      { pkgs, user, ... }:
      {
        environment.systemPackages = [
          (pkgs.firefox-bin-unwrapped.override { systemLocale = user.locale; })
        ];
      };

    homeManager =
      {
        config,
        pkgs,
        user,
        ...
      }:
      let
        inherit (pkgs.stdenv.hostPlatform) isDarwin;
        inherit (config.programs.firefox) configPath profiles;
        # Firefox's hash of "/Applications/Nix Apps/Firefox.app/Contents/MacOS".
        installHash = "345C0F107E0AFBD6";
        language = lib.head (lib.splitString "_" user.locale);
      in
      {
        programs.firefox = {
          enable = true;
          package = lib.mkIf isDarwin null;
          languagePacks = lib.mkIf (!isDarwin) [ language ];
          # Otherwise Firefox lets a leftover installs.ini override profiles.ini.
          profileVersion = lib.mkIf isDarwin 2;
          profiles.default = { };
          policies = {
            DisableAppUpdate = true;
            DontCheckDefaultBrowser = true;
            RequestedLocales = lib.mkIf (!isDarwin) [ language ];
          };
        };

        # Without a default profile for this installation, Firefox tries to add
        # one to this read-only file and fails to start.
        home.file."${configPath}/profiles.ini" = lib.mkIf isDarwin {
          text = lib.generators.toINI { } {
            "Install${installHash}" = {
              Default = "Profiles/${profiles.default.path}";
              Locked = 1;
            };
          };
        };
      };
  };
}
