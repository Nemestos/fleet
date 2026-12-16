{ lib, ... }:
{
  flake.modules.darwin.macos-defaults.time.timeZone = "Europe/Paris";

  flake.modules.darwin.macos-defaults.system.defaults = {
    NSGlobalDomain = {
      AppleShowAllExtensions = true;
      ApplePressAndHoldEnabled = false; # key repeat instead of the accent popup
      KeyRepeat = 2;
      InitialKeyRepeat = 15;
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticDashSubstitutionEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;
      NSAutomaticQuoteSubstitutionEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;
      NSDocumentSaveNewDocumentsToCloud = false;
      AppleKeyboardUIMode = 3; # Tab moves through every control, buttons included
      "com.apple.mouse.tapBehavior" = 1; # tap to click, login window included
    };

    trackpad = {
      Clicking = true;
      TrackpadRightClick = true;
    };

    finder = {
      AppleShowAllFiles = true;
      ShowPathbar = true;
      ShowStatusBar = true;
      FXPreferredViewStyle = "Nlsv"; # list view
      FXDefaultSearchScope = "SCcf"; # current folder
      FXEnableExtensionChangeWarning = false;
      _FXShowPosixPathInTitle = true;
      _FXSortFoldersFirst = true;
      NewWindowTarget = "Home";
      FXRemoveOldTrashItems = true; # after 30 days
    };

    dock = {
      autohide = true;
      show-recents = false;
      mru-spaces = false;
      # Each app's feature pins its own tile: `persistent-apps = lib.mkOrder <position> [ app ]`.
      persistent-others = [ ];
      tilesize = 48;
      minimize-to-application = true;
      mineffect = "scale";
      # 1: no hot corner; removing a line would leave the old action in place.
      wvous-tl-corner = 1;
      wvous-tr-corner = 1;
      wvous-bl-corner = 1;
      wvous-br-corner = 1;
    };

    controlcenter.BatteryShowPercentage = true;
    # Clicking the wallpaper does not hide every window.
    WindowManager.EnableStandardClickToShowDesktop = false;

    CustomUserPreferences."com.apple.desktopservices" = {
      DSDontWriteNetworkStores = true;
      DSDontWriteUSBStores = true;
    };
  };

  flake.modules.homeManager.macos-defaults =
    { config, osConfig, ... }:
    let
      tiles = osConfig.system.defaults.dock.persistent-apps;
      dockApps = map (tile: tile.tile-data.file-data._CFURLString) tiles;
    in
    {
      # Null: no feature pins an app, and nix-darwin leaves the Dock alone.
      fleet.checks.macos-dock-apps = lib.mkIf (tiles != null) ''
        plist=${lib.escapeShellArg "${config.home.homeDirectory}/Library/Preferences/com.apple.dock.plist"}
        ${lib.concatImapStringsSep "\n" (index: app: ''
          actual=$(/usr/libexec/PlistBuddy -c ${lib.escapeShellArg "Print :persistent-apps:${toString (index - 1)}:tile-data:file-data:_CFURLString"} "$plist" 2>/dev/null || true)
          expected=${lib.escapeShellArg app}
          # No trailing slash when the tile is written before the app exists: its first activation.
          expected_url=${lib.escapeShellArg "file://${builtins.replaceStrings [ " " ] [ "%20" ] app}"}
          if [ "$actual" != "$expected" ] && [ "''${actual%/}" != "$expected_url" ]; then
            printf '%s\n' "Dock app ${toString index}: expected $expected or $expected_url with or without a trailing slash, got $actual"
            exit 1
          fi
        '') dockApps}
        if /usr/libexec/PlistBuddy -c ${lib.escapeShellArg "Print :persistent-apps:${toString (lib.length dockApps)}:tile-data:file-data:_CFURLString"} "$plist" >/dev/null 2>&1; then
          echo "Dock has unexpected extra apps"
          exit 1
        fi
      '';
    };
}
