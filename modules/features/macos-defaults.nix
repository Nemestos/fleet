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
      Clicking = true; # tap to click
      TrackpadRightClick = true; # two-finger secondary click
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
      persistent-apps = [ ];
      persistent-others = [ ];
      tilesize = 48;
      minimize-to-application = true;
      mineffect = "scale";
      # Hot corners: top left Mission Control, bottom right the desktop.
      wvous-tl-corner = 2;
      wvous-br-corner = 4;
    };

    controlcenter.BatteryShowPercentage = true;
    screencapture.show-thumbnail = false; # saved at once, no floating preview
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
      # macOS falls back to the Desktop if the folder does not exist.
      home.file."Pictures/Screenshots/.keep".text = "";
      targets.darwin.defaults."com.apple.screencapture".location =
        "${config.home.homeDirectory}/Pictures/Screenshots";
    };
}
