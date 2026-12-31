{
  den.aspects.plasma.browser-integration.provides.to-users.homeManager =
    { pkgs, ... }:
    {
      programs.firefox = {
        # The Plasma module only adds it to the Firefox of `programs.firefox` in NixOS.
        nativeMessagingHosts = [ pkgs.kdePackages.plasma-browser-integration ];
        policies.ExtensionSettings."plasma-browser-integration@kde.org" = {
          installation_mode = "force_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/plasma-integration/latest.xpi";
        };
      };
    };
}
