let
  macosKeyboardLayouts.fr = {
    InputSourceKind = "Keyboard Layout";
    "KeyboardLayout ID" = 1;
    "KeyboardLayout Name" = "French";
  };
in
{
  den.aspects.locale.provides.to-hosts = {
    nixos =
      { user, ... }:
      {
        i18n.defaultLocale = "${user.locale}.UTF-8";
        time.timeZone = user.timeZone;
        services.xserver.xkb.layout = user.keyboardLayout;
        console.useXkbConfig = true;
      };

    # macOS sets the time zone from the current location.
    darwin =
      { user, ... }:
      {
        system.defaults.CustomUserPreferences."com.apple.HIToolbox".AppleEnabledInputSources = [
          macosKeyboardLayouts.${user.keyboardLayout}
          {
            "Bundle ID" = "com.apple.CharacterPaletteIM";
            InputSourceKind = "Non Keyboard Input Method";
          }
        ];
      };
  };
}
