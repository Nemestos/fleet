{
  den.aspects.firefox.theme.homeManager = {
    stylix.targets.firefox = {
      enable = true;
      profileNames = [ "default" ];
      colorTheme.enable = true;
    };

    programs.firefox = {
      policies.ExtensionSettings."FirefoxColor@mozilla.com".default_area = "navbar";

      profiles.default = {
        # Required to write the theme's extension settings.
        extensions.force = true;
        # Otherwise Firefox disables the theme extension until approved by hand.
        settings."extensions.autoDisableScopes" = 0;
      };
    };
  };
}
