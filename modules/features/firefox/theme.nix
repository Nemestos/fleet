{ lib, ... }:
{
  den.aspects.firefox.theme.homeManager =
    { config, ... }:
    let
      inherit (config.lib.stylix) colors;

      highlight = {
        r = colors.base02-rgb-r;
        g = colors.base02-rgb-g;
        b = colors.base02-rgb-b;
      };
    in
    {
      stylix.targets.firefox = {
        enable = true;
        profileNames = [ "default" ];
        colorTheme.enable = true;
      };

      programs.firefox = {
        policies.ExtensionSettings."FirefoxColor@mozilla.com".default_area = "navbar";

        profiles.default = {
          extensions = {
            # Required to write the theme's extension settings.
            force = true;
            # Stylix puts light text on light highlights, which is unreadable.
            settings."FirefoxColor@mozilla.com".settings.theme.colors = lib.genAttrs [
              "button_background_active"
              "popup_highlight"
              "sidebar_highlight"
            ] (_: lib.mkForce highlight);
          };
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
