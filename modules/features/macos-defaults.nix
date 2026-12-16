{ config, lib, ... }:
let
  inherit (config.flake.meta) owner;
  dockApps = [
    "/Users/${owner.username}/Applications/Home Manager Apps/Ghostty.app"
    "/Users/${owner.username}/Applications/Home Manager Apps/Zed.app"
    "/Applications/Firefox.app"
    "/Applications/Claude.app"
    "/Applications/1Password.app"
    "/Applications/Stremio.app"
  ];
in
{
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
      persistent-apps = dockApps;
      persistent-others = [ ];
      tilesize = 48;
      minimize-to-application = true;
      mineffect = "scale";
      # Hot corners: top left Mission Control, bottom right the desktop.
      wvous-tl-corner = 2;
      wvous-br-corner = 4;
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
    { config, ... }:
    {
      fleet.checks.macos-dock-apps = ''
        plist=${lib.escapeShellArg "${config.home.homeDirectory}/Library/Preferences/com.apple.dock.plist"}
        ${lib.concatImapStringsSep "\n" (index: app: ''
          actual=$(/usr/libexec/PlistBuddy -c ${lib.escapeShellArg "Print :persistent-apps:${toString (index - 1)}:tile-data:file-data:_CFURLString"} "$plist" 2>/dev/null || true)
          expected=${lib.escapeShellArg app}
          expected_url=${lib.escapeShellArg "file://${builtins.replaceStrings [ " " ] [ "%20" ] app}/"}
          if [ "$actual" != "$expected" ] && [ "$actual" != "$expected_url" ]; then
            printf '%s\n' "Dock app ${toString index}: expected $expected or $expected_url, got $actual"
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
