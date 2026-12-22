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
        inherit (config.programs.firefox) configPath profiles;
        profileName = "default";
        # Firefox's hash of "/Applications/Nix Apps/Firefox.app/Contents/MacOS".
        installHash = "345C0F107E0AFBD6";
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
          # Otherwise Firefox lets a leftover installs.ini override profiles.ini.
          profileVersion = lib.mkIf isDarwin 2;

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

        # Without a default profile for this installation, Firefox tries to add
        # one to this read-only file and fails to start.
        home.file."${configPath}/profiles.ini" = lib.mkIf isDarwin {
          text = lib.generators.toINI { } {
            "Install${installHash}" = {
              Default = "Profiles/${profiles.${profileName}.path}";
              Locked = 1;
            };
          };
        };

        stylix.targets.firefox = {
          profileNames = [ profileName ];
          colorTheme.enable = true;
        };
      };
  };
}
