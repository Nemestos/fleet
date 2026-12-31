{
  den.aspects.plasma.session.provides.to-users.homeManager = {
    programs.plasma.session.sessionRestore.restoreOpenApplicationsOnLogin = "startWithEmptySession";

    # Nix installs the updates, so Discover has none to announce.
    xdg.configFile."autostart/org.kde.discover.notifier.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Discover
      Hidden=true
    '';
  };
}
