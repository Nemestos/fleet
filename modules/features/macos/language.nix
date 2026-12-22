{ lib, ... }:
{
  den.aspects.macos.language.provides.to-users.homeManager =
    { user, ... }:
    {
      targets.darwin.defaults.NSGlobalDomain = {
        AppleLanguages = [ (lib.replaceStrings [ "_" ] [ "-" ] user.locale) ];
        AppleLocale = user.locale;
      };
    };
}
