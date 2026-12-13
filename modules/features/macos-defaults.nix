# macOS settings recommended for development: no "smart" text substitutions (they break code),
# fast key repeat, visible hidden files and extensions, an empty Dock, no .DS_Store on shared
# drives.
{ config, ... }:
{
  flake.modules.darwin.macos-defaults = {
    system.defaults = {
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
        FXDefaultSearchScope = "SCcf"; # search the current folder
        FXEnableExtensionChangeWarning = false;
        _FXShowPosixPathInTitle = true;
      };

      dock = {
        autohide = true;
        show-recents = false;
        mru-spaces = false; # keep Spaces in a fixed order
        # No pinned apps or folders: launch with Spotlight (⌘ Space).
        persistent-apps = [ ];
        persistent-others = [ ];
      };

      CustomUserPreferences."com.apple.desktopservices" = {
        DSDontWriteNetworkStores = true;
        DSDontWriteUSBStores = true;
      };
    };

    home-manager.sharedModules = [ config.flake.modules.homeManager.macos-defaults ];
  };

  # Screenshots in their own folder (created here: macOS falls back to the Desktop without it).
  flake.modules.homeManager.macos-defaults =
    { config, ... }:
    {
      home.file."Pictures/Screenshots/.keep".text = "";
      targets.darwin.defaults."com.apple.screencapture".location =
        "${config.home.homeDirectory}/Pictures/Screenshots";
    };
}
