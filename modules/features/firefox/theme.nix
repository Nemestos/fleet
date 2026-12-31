{ lib, ... }:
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
        settings = {
          # Otherwise Firefox disables the theme extension until approved by hand.
          "extensions.autoDisableScopes" = 0;
          # Stylix uses the size of the desktop's menus, but websites are designed for 16.
          "font.size.variable.x-western" = lib.mkForce 16;
        };
      };
    };
  };
}
