# Screenshots: capture, annotate, OCR, scroll capture, recording. Native, GPL-3.0.
# https://github.com/sw33tLie/macshot
# Homebrew cask: nixpkgs lags several releases behind, and Screen Recording permission is tied to
# a stable /Applications path signed by the developer.
{
  flake.modules.darwin.macshot.homebrew.casks = [ "macshot" ];

  # macOS gives up ⌘⇧3/4/5/6 (and their ⌃ copy-to-clipboard variants) so macshot can take them:
  # its own defaults (⌘⇧X/F/T/R/S/H) shadow Zed, Firefox and Finder. macshot's hotkeys are set
  # in its Preferences. `-dict-add` edits these entries only; writing AppleSymbolicHotKeys as a
  # whole (targets.darwin.defaults) would reset every other system shortcut.
  flake.modules.homeManager.macshot =
    { lib, ... }:
    let
      # Symbolic hotkey id → its default key: ASCII code, virtual key code, modifier flags.
      cmdShift = 131072 + 1048576;
      ctrlCmdShift = 262144 + cmdShift;
      key =
        ascii: code: mods:
        lib.concatMapStrings (n: "<integer>${toString n}</integer>") [
          ascii
          code
          mods
        ];
      screenshotHotkeys = {
        "28" = key 51 20 cmdShift; # ⌘⇧3 screen to file
        "29" = key 51 20 ctrlCmdShift; # ⌃⌘⇧3 screen to clipboard
        "30" = key 52 21 cmdShift; # ⌘⇧4 area to file
        "31" = key 52 21 ctrlCmdShift; # ⌃⌘⇧4 area to clipboard
        "184" = key 53 23 cmdShift; # ⌘⇧5 screenshot and recording options
        "181" = key 54 22 cmdShift; # ⌘⇧6 Touch Bar to file
        "182" = key 54 22 ctrlCmdShift; # ⌃⌘⇧6 Touch Bar to clipboard
      };
      # XML, not the `{ enabled = 0; }` syntax: that one stores every value as a string.
      disable =
        id: parameters:
        "run /usr/bin/defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add ${id} "
        + "'<dict><key>enabled</key><false/><key>value</key><dict><key>type</key><string>standard</string>"
        + "<key>parameters</key><array>${parameters}</array></dict></dict>'";
    in
    {
      home.activation.disableScreenshotHotkeys = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        ${lib.concatStringsSep "\n" (lib.mapAttrsToList disable screenshotHotkeys)}
        # Applies the change without logging out.
        run /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
      '';
    };
}
