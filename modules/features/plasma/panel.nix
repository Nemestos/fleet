{ inputs, ... }:
{
  flake-file.inputs.plasma-manager = {
    url = "github:nix-community/plasma-manager";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      home-manager.follows = "home-manager";
    };
  };

  den.aspects.plasma.panel.provides.to-users.homeManager = {
    imports = [ inputs.plasma-manager.homeModules.plasma-manager ];

    programs.plasma = {
      enable = true;
      panels = [
        {
          location = "bottom";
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
    };
  };
}
