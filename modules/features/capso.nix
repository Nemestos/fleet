# Screenshots and screen recording: capture, annotate, OCR, scrolling capture, history. MIT.
# https://github.com/lzhgus/Capso
# Not sandboxed, so its shortcuts live in ~/Library/Preferences and can be declared here
# (macshot, sandboxed, keeps them in a container macOS shields from other apps).
{ lib, ... }:
let
  # Carbon virtual key codes: physical keys, so the digit row on AZERTY too.
  digit = {
    "1" = 18;
    "2" = 19;
    "3" = 20;
    "4" = 21;
    "5" = 23;
    "6" = 22;
  };

  # A Capso shortcut on ⌘⇧<digit>, as KeyboardShortcuts stores it: a JSON string.
  cmdShift =
    n:
    builtins.toJSON {
      carbonKeyCode = digit.${n};
      carbonModifiers = 256 + 512; # cmdKey + shiftKey
    };

  # macOS symbolic hotkeys: modifier flags, and a key as its plist parameters.
  macCmdShift = 131072 + 1048576;
  macCtrlCmdShift = 262144 + macCmdShift;
  key =
    ascii: code: mods:
    lib.concatMapStrings (n: "<integer>${toString n}</integer>") [
      ascii
      code
      mods
    ];

  # Turns one symbolic hotkey off. XML, not the `{ enabled = 0; }` syntax: that one stores every value as a string.
  # Check the stored types with `plutil -extract AppleSymbolicHotKeys.<id> xml1 -o - <plist>`.
  disable =
    id: parameters:
    "run /usr/bin/defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add ${id} "
    + "'<dict><key>enabled</key><false/><key>value</key><dict><key>type</key><string>standard</string>"
    + "<key>parameters</key><array>${parameters}</array></dict></dict>'";
in
{
  flake.modules.darwin.capso.homebrew.casks = [ "capso" ];

  # Capso takes ⌘⇧1 to ⌘⇧6 from macOS.
  flake.modules.homeManager.capso =
    # home-manager's lib: it adds lib.hm.
    { config, lib, ... }:
    let
      screenshots = "Pictures/Screenshots";

      # Capso's shortcuts go through sindresorhus/KeyboardShortcuts: key `KeyboardShortcuts_<name>`
      # (names in App/Sources/Preferences/Tabs/ShortcutSettingsView.swift), value the shortcut as a
      # JSON string, or false for none. `defaults import` merges, so other settings are kept; a change
      # made in Capso lasts until the next activation.
      capsoShortcuts = {
        captureAllInOne = cmdShift "5"; # area, fullscreen, window, scrolling, OCR, recording
        captureArea = cmdShift "4";
        captureFullscreen = cmdShift "3";
        captureText = cmdShift "2"; # OCR
        captureAreaToClipboard = cmdShift "1";
        screenshotHistory = cmdShift "6";
        # Defaults on ⌥⇧ digits and letters, which type characters on French layouts. All of them
        # stay reachable from All-in-One or the menu bar.
        captureWindow = false;
        recordScreen = false;
        captureScrolling = false;
        captureAreaAndShare = false;
        captureAreaAndAnnotate = false;
        captureAndTranslate = false;
        translateSelectedText = false;
      };

      # macOS gives up the same keys (and their ⌃ copy-to-clipboard variants). Symbolic hotkey id →
      # its default key: ASCII code, virtual key code, modifier flags. `-dict-add` edits these
      # entries only; writing AppleSymbolicHotKeys as a whole (targets.darwin.defaults) would reset
      # every other system shortcut.
      screenshotHotkeys = {
        "28" = key 51 20 macCmdShift; # ⌘⇧3 screen to file
        "29" = key 51 20 macCtrlCmdShift; # ⌃⌘⇧3 screen to clipboard
        "30" = key 52 21 macCmdShift; # ⌘⇧4 area to file
        "31" = key 52 21 macCtrlCmdShift; # ⌃⌘⇧4 area to clipboard
        "184" = key 53 23 macCmdShift; # ⌘⇧5 screenshot and recording options
        "181" = key 54 22 macCmdShift; # ⌘⇧6 Touch Bar to file
        "182" = key 54 22 macCtrlCmdShift; # ⌃⌘⇧6 Touch Bar to clipboard
      };
    in
    {
      targets.darwin.defaults."com.awesomemacapps.capso" =
        lib.mapAttrs' (name: lib.nameValuePair "KeyboardShortcuts_${name}") capsoShortcuts
        // {
          # Saved here rather than on the Desktop, Capso's default. A path string is read as a file
          # URL (UserDefaults url(forKey:)), as Capso stores the folder picked in its settings.
          exportLocation = "${config.home.homeDirectory}/${screenshots}";
        };
      home.file."${screenshots}/.keep".text = ""; # Capso does not create the folder

      fleet.checks.capso-export-location = ''
        location=$(/usr/bin/defaults read com.awesomemacapps.capso exportLocation)
        if [ "$location" != "${config.home.homeDirectory}/${screenshots}" ]; then
          echo "exportLocation is $location"
          exit 1
        fi
      '';

      home.activation.disableScreenshotHotkeys = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        ${lib.concatStringsSep "\n" (lib.mapAttrsToList disable screenshotHotkeys)}
        # Applies the change without logging out.
        run /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
      '';
    };

  flake.tests.capso = {
    "test cmdShift: Carbon key code of the physical digit, cmd and shift" = {
      expr = builtins.fromJSON (cmdShift "4");
      expected = {
        carbonKeyCode = 21;
        carbonModifiers = 768;
      };
    };
    "test each digit is its own key" = {
      expr = lib.length (lib.unique (lib.attrValues digit));
      expected = lib.length (lib.attrNames digit);
    };
    "test key: plist integers, in order" = {
      expr = key 51 20 macCmdShift;
      expected = "<integer>51</integer><integer>20</integer><integer>1179648</integer>";
    };
    "test disable writes a boolean false, not the string 0" = {
      expr = lib.hasInfix "<key>enabled</key><false/>" (disable "28" "");
      expected = true;
    };
    "test disable edits one entry, never the whole dictionary" = {
      expr = lib.hasInfix "AppleSymbolicHotKeys -dict-add 28 " (disable "28" "");
      expected = true;
    };
  };
}
