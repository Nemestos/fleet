{ den, ... }:
{
  den.aspects.firefox = {
    includes = [ (den.batteries.unfree [ "firefox-bin-unwrapped" ]) ];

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
        lib,
        pkgs,
        ...
      }:
      let
        inherit (pkgs.stdenv.hostPlatform) isDarwin;
        profileName = "default";
        addon = slug: {
          default_area = "navbar";
          installation_mode = "force_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
        };
      in
      {
        programs.firefox = {
          enable = true;
          package = lib.mkIf isDarwin null;
          # macOS 27 only lets Mozilla-signed programs write to Firefox's usual directory.
          configPath = lib.mkIf isDarwin "Library/Application Support/org.nixos.firefox";

          policies = {
            AIControls.Default = {
              Value = "blocked";
              Locked = true;
            };

            DisableAppUpdate = true;
            DisableFirefoxStudies = true;
            DisableTelemetry = true;
            DontCheckDefaultBrowser = true;

            # 1Password fills these in.
            AutofillAddressEnabled = false;
            AutofillCreditCardEnabled = false;
            PasswordManagerEnabled = false;

            EnableTrackingProtection.Category = "strict";
            HttpsOnlyMode = "enabled";

            FirefoxHome = {
              # Otherwise Firefox Sync brings back the choices of other devices.
              Locked = true;
              SponsoredStories = false;
              SponsoredTopSites = false;
              Stories = false;
            };
            Preferences."browser.newtabpage.activity-stream.default.sites" = {
              Value = "";
              Status = "locked";
            };
            FirefoxSuggest = {
              ImproveSuggest = false;
              SponsoredSuggestions = false;
            };
            UserMessaging = {
              ExtensionRecommendations = false;
              FeatureRecommendations = false;
              MoreFromMozilla = false;
              SkipOnboarding = true;
            };

            ExtensionSettings = {
              "{d634138d-c276-4fc8-924b-40a0ea21d284}" = addon "1password-x-password-manager";
              "FirefoxColor@mozilla.com".default_area = "navbar";
              "uBlock0@raymondhill.net" = addon "ublock-origin";
            };
          };

          profiles.${profileName} = {
            # Required to write the theme's extension settings.
            extensions.force = true;
            settings = {
              # Otherwise Firefox disables the theme extension until approved by hand.
              "extensions.autoDisableScopes" = 0;

              # Default from Firefox 163: remove it then. Before that, the account's choices
              # win, and changing them deletes data for every device.
              "services.sync.perDeviceEngineChoices" = true;
              "services.sync.engine.addons" = false;
              "services.sync.engine.addresses" = false;
              "services.sync.engine.creditcards" = false;
              "services.sync.engine.passwords" = false;
              "services.sync.engine.prefs" = false;
            };
          };
        };

        # launchd forgets variables at logout, so set them again at each login.
        launchd.agents.firefox-environment = lib.mkIf isDarwin {
          enable = true;
          config = {
            ProgramArguments = [
              "/bin/launchctl"
              "setenv"
              "MOZ_APP_DATA"
              "${config.home.homeDirectory}/${config.programs.firefox.configPath}"
              # Otherwise Firefox fails to start, unable to edit the read-only profiles.ini.
              "MOZ_LEGACY_PROFILES"
              "1"
            ];
            RunAtLoad = true;
          };
        };

        stylix.targets.firefox = {
          profileNames = [ profileName ];
          colorTheme.enable = true;
        };
      };
  };
}
