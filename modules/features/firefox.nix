# Firefox (Homebrew cask: Mozilla's signed build, which updates itself, required by 1Password)
# configured through enterprise policies, written by home-manager to macOS defaults. The profile
# is untouched: Firefox Sync keeps working. Check `about:policies` (no errors) after a switch.
# Reference: https://firefox-admin-docs.mozilla.org/reference/policies/
{ config, lib, ... }:
let
  # Extension ID → addons.mozilla.org slug.
  extensions = {
    "uBlock0@raymondhill.net" = "ublock-origin";
    "{d634138d-c276-4fc8-924b-40a0ea21d284}" = "1password-x-password-manager";
  };

  # Theme (also colors the new tab page); installed themes become the active one.
  theme = {
    id = "{eb8c4a94-e603-49ef-8e81-73d3c4cc04ff}";
    slug = "gruvbox-dark-theme";
  };

  fromAmo = slug: {
    installation_mode = "force_installed";
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
  };
in
{
  flake.modules.homeManager.firefox.programs.firefox = {
    enable = true;
    package = null; # installed by the cask

    policies = {
      ExtensionSettings =
        lib.mapAttrs (
          _: slug:
          fromAmo slug
          // {
            default_area = "navbar"; # pinned to the toolbar, not hidden in the extensions menu
            private_browsing = true;
          }
        ) extensions
        // {
          ${theme.id} = fromAmo theme.slug;
        };

      # No data sent to Mozilla, no experiments run remotely.
      DisableTelemetry = true;
      DisableFirefoxStudies = true;

      # No ads, promotions or onboarding: new tab, address bar, feature tours.
      FirefoxHome = {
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

      # AI features off, except translations (they run locally).
      AIControls = {
        Default.Value = "blocked";
        Translations.Value = "available";
      };

      # 1Password handles passwords, addresses and cards.
      PasswordManagerEnabled = false;
      AutofillAddressEnabled = false;
      AutofillCreditCardEnabled = false;

      # HTTPS everywhere, with a per-site exception button.
      HttpsOnlyMode = "enabled";

      # Defaults the user can still change in the settings.
      Preferences =
        lib.mapAttrs
          (_: value: {
            Value = value;
            Status = "default";
          })
          {
            "browser.contentblocking.category" = "strict"; # Enhanced Tracking Protection: strict
            "privacy.globalprivacycontrol.enabled" = true; # ask sites not to sell or share data
            "browser.aboutConfig.showWarning" = false;
            # Clean new tab page: no default shortcuts (Wikipedia, YouTube…), no weather.
            "browser.topsites.useRemoteSetting" = false;
            "browser.newtabpage.activity-stream.default.sites" = "";
            "browser.newtabpage.activity-stream.showWeather" = false;
          };
    };
  };

  flake.modules.darwin.firefox = {
    homebrew = {
      enable = true;
      casks = [ "firefox" ];
    };
    home-manager.sharedModules = [ config.flake.modules.homeManager.firefox ];
  };
}
