# Homebrew cask: 1Password only trusts Mozilla's signed build. Policies are written to macOS
# defaults; the profile is left to Firefox Sync.
# https://firefox-admin-docs.mozilla.org/reference/policies/
{ lib, ... }:
let
  # Extension ID → addons.mozilla.org slug.
  extensions = {
    "uBlock0@raymondhill.net" = "ublock-origin";
    "{d634138d-c276-4fc8-924b-40a0ea21d284}" = "1password-x-password-manager";
  };
  # A dark theme only: Firefox stays dark whatever macOS's appearance, unlike the other apps.
  themes.gruvbox = {
    id = "{eb8c4a94-e603-49ef-8e81-73d3c4cc04ff}";
    slug = "gruvbox-dark-theme";
  };

  fromAmo = slug: {
    installation_mode = "force_installed";
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
  };
  userDefault = value: {
    Value = value;
    Status = "default";
  };
in
{
  flake.modules.darwin.firefox = {
    homebrew.casks = [ "firefox" ];
    system.defaults.dock.persistent-apps = lib.mkOrder 300 [ "/Applications/Firefox.app" ];
  };

  flake.modules.homeManager.firefox =
    { config, ... }:
    let
      theme = themes.${config.fleet.style.theme};
    in
    {
      programs.firefox = {
        enable = true;
        package = null;

        policies = {
          ExtensionSettings =
            lib.mapAttrs (
              _: slug:
              fromAmo slug
              // {
                default_area = "navbar";
                private_browsing = true;
              }
            ) extensions
            // {
              ${theme.id} = fromAmo theme.slug;
            };

          DisableTelemetry = true;
          DisableFirefoxStudies = true;

          FirefoxHome = {
            TopSites = false;
            SponsoredTopSites = false;
            Stories = false;
            SponsoredStories = false;
          };
          FirefoxSuggest = {
            SponsoredSuggestions = false;
            ImproveSuggest = false;
          };
          UserMessaging = {
            ExtensionRecommendations = false;
            FeatureRecommendations = false;
            UrlbarInterventions = false;
            MoreFromMozilla = false;
            SkipOnboarding = true;
          };

          AIControls = {
            Default.Value = "blocked";
            Translations.Value = "available"; # runs locally
          };

          # 1Password handles these.
          PasswordManagerEnabled = false;
          AutofillAddressEnabled = false;
          AutofillCreditCardEnabled = false;

          HttpsOnlyMode = "enabled";

          Preferences = lib.mapAttrs (_: userDefault) {
            "browser.contentblocking.category" = "strict";
            "privacy.globalprivacycontrol.enabled" = true;
            "browser.aboutConfig.showWarning" = false;
            "browser.newtabpage.activity-stream.showWeather" = false;
          };
        };
      };
    };
}
