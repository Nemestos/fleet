{
  den.aspects.plasma.panel.provides.to-users.homeManager.programs.plasma.panels = [
    {
      floating = true;
      widgets = [
        "org.kde.plasma.kickoff"
        {
          iconTasks.launchers = map (application: "applications:${application}.desktop") [
            "org.kde.dolphin"
            "firefox"
            "com.mitchellh.ghostty"
            "dev.zed.Zed"
            "vesktop"
            "steam"
          ];
        }
        "org.kde.plasma.marginsseparator"
        "org.kde.plasma.systemtray"
        "org.kde.plasma.digitalclock"
        "org.kde.plasma.showdesktop"
      ];
    }
  ];
}
