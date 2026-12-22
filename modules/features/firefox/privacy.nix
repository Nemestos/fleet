{
  den.aspects.firefox.privacy.homeManager.programs.firefox.policies = {
    AIControls.Default = {
      Value = "blocked";
      Locked = true;
    };

    DisableFirefoxStudies = true;
    DisableTelemetry = true;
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
  };
}
