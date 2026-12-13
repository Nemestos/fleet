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
    };

    finder = {
      AppleShowAllFiles = true;
      ShowPathbar = true;
      ShowStatusBar = true;
      FXPreferredViewStyle = "Nlsv"; # list view
      FXDefaultSearchScope = "SCcf"; # current folder
      FXEnableExtensionChangeWarning = false;
      _FXShowPosixPathInTitle = true;
    };

    dock = {
      autohide = true;
      show-recents = false;
      mru-spaces = false;
      persistent-apps = [ ];
      persistent-others = [ ];
    };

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
