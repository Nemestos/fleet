{ lib, ... }:
let
  # `urls` prints each tile's _CFURLString: a path, or macOS's file:// URL (ending in / once the app exists).
  dockShows = urls: apps: ''
    diff <(printf '%s\n' ${lib.escapeShellArgs apps}) <(${urls} | sed -e 's|^file://||' -e 's|/$||' -e 's|%20| |g')
  '';
in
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
      fleet.checks.macos-dock-apps = lib.mkIf (tiles != null) (
        ''
          plist=${lib.escapeShellArg "${config.home.homeDirectory}/Library/Preferences/com.apple.dock.plist"}
          urls() {
            count=$(/usr/bin/plutil -extract persistent-apps raw "$plist")
            for ((i = 0; i < count; i++)); do
              /usr/bin/plutil -extract "persistent-apps.$i.tile-data.file-data._CFURLString" raw "$plist"
            done
          }
        ''
        + dockShows "urls" dockApps
      );
    };

  perSystem =
    { pkgs, ... }:
    {
      checks.macos-dock-apps-selftest =
        let
          check =
            apps:
            lib.getExe (
              pkgs.writeShellApplication {
                name = "check";
                text = ''
                  urls() { printf '%s\n' file:///Applications/Home%20Manager%20Apps/Ghostty.app/ /Applications/Zed.app; }
                ''
                + dockShows "urls" apps;
              }
            );
          apps = [
            "/Applications/Home Manager Apps/Ghostty.app"
            "/Applications/Zed.app"
          ];
        in
        pkgs.runCommand "macos-dock-apps-selftest" { } ''
          ${check apps}
          if ${check (lib.tail apps)} > report; then
            echo "passed although the Dock has an app too many"
            exit 1
          fi
          grep -qx '> /Applications/Home Manager Apps/Ghostty.app' report
          touch $out
        '';
    };
}
