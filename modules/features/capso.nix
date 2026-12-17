# Screenshots and recording. https://github.com/lzhgus/Capso
# Not sandboxed, unlike macshot: its preferences can be written from here.
{ lib, ... }:
let
  app = "/Applications/Capso.app";

  # Carbon virtual key codes: physical keys, so the digit row on AZERTY too.
  digit = {
    "1" = 18;
    "2" = 19;
    "3" = 20;
    "4" = 21;
    "5" = 23;
    "6" = 22;
  };

  # As sindresorhus/KeyboardShortcuts stores it: a JSON string.
  carbonCmdShift =
    n:
    builtins.toJSON {
      carbonKeyCode = digit.${n};
      carbonModifiers = 256 + 512; # cmdKey + shiftKey
    };

  nsEventCmdShift = 131072 + 1048576;
  nsEventCtrlCmdShift = 262144 + nsEventCmdShift;
  hotkeyParams =
    ascii: code: mods:
    lib.concatMapStrings (n: "<integer>${toString n}</integer>") [
      ascii
      code
      mods
    ];

  # XML: the `{ enabled = 0; }` syntax would store every value as a string.
  disable =
    id: parameters:
    "run /usr/bin/defaults write com.apple.symbolichotkeys AppleSymbolicHotKeys -dict-add ${id} "
    + "'<dict><key>enabled</key><false/><key>value</key><dict><key>type</key><string>standard</string>"
    + "<key>parameters</key><array>${parameters}</array></dict></dict>'";
in
{
  flake.modules.darwin.capso.homebrew.casks = [ "capso" ];

  flake.modules.homeManager.capso =
    { config, lib, ... }:
    let
      screenshots = "Pictures/Screenshots";

      # Names: App/Sources/Preferences/Tabs/ShortcutSettingsView.swift. A change in Capso lasts until the next activation.
      capsoShortcuts = {
        captureAllInOne = carbonCmdShift "5"; # area, fullscreen, window, scrolling, OCR, recording
        captureArea = carbonCmdShift "4";
        captureFullscreen = carbonCmdShift "3";
        captureText = carbonCmdShift "2"; # OCR
        captureAreaToClipboard = carbonCmdShift "1";
        screenshotHistory = carbonCmdShift "6";
        # Their defaults, ⌥⇧ keys, type characters on French layouts.
        captureWindow = false;
        recordScreen = false;
        captureScrolling = false;
        captureAreaAndShare = false;
        captureAreaAndAnnotate = false;
        captureAndTranslate = false;
        translateSelectedText = false;
      };

      # Edited one by one: writing AppleSymbolicHotKeys whole would reset every system shortcut.
      screenshotHotkeys = {
        "28" = hotkeyParams 51 20 nsEventCmdShift; # ⌘⇧3 screen to file
        "29" = hotkeyParams 51 20 nsEventCtrlCmdShift; # ⌃⌘⇧3 screen to clipboard
        "30" = hotkeyParams 52 21 nsEventCmdShift; # ⌘⇧4 area to file
        "31" = hotkeyParams 52 21 nsEventCtrlCmdShift; # ⌃⌘⇧4 area to clipboard
        "184" = hotkeyParams 53 23 nsEventCmdShift; # ⌘⇧5 screenshot and recording options
        "181" = hotkeyParams 54 22 nsEventCmdShift; # ⌘⇧6 Touch Bar to file
        "182" = hotkeyParams 54 22 nsEventCtrlCmdShift; # ⌃⌘⇧6 Touch Bar to clipboard
      };
    in
    {
      fleet.loginApps.capso = app; # its shortcuts work only while it runs

      targets.darwin.defaults."com.awesomemacapps.capso" =
        lib.mapAttrs' (name: lib.nameValuePair "KeyboardShortcuts_${name}") capsoShortcuts
        // {
          exportLocation = "${config.home.homeDirectory}/${screenshots}";
          SUAutomaticallyUpdate = true; # Sparkle installs updates without asking: brew skips this cask (auto_updates)
        };
      home.file."${screenshots}/.keep".text = ""; # Capso does not create the folder

      fleet.checks = {
        capso-export-location = ''
          location=$(/usr/bin/defaults read com.awesomemacapps.capso exportLocation)
          if [ "$location" != "${config.home.homeDirectory}/${screenshots}" ]; then
            echo "exportLocation is $location"
            exit 1
          fi
        '';
        capso-auto-update = ''
          if [ "$(/usr/bin/defaults read com.awesomemacapps.capso SUAutomaticallyUpdate 2>&1)" != 1 ]; then
            echo "Capso asks before installing its updates"
            exit 1
          fi
        '';
      };

      # Not undone by removing the feature: re-enable them in System Settings > Keyboard > Keyboard Shortcuts.
      home.activation.disableScreenshotHotkeys = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        ${lib.concatStringsSep "\n" (lib.mapAttrsToList disable screenshotHotkeys)}
        # Applies it without logging out.
        run /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
      '';
    };

  flake.tests.capso = {
    "test carbonCmdShift: Carbon key code of the physical digit, cmd and shift" = {
      expr = builtins.fromJSON (carbonCmdShift "4");
      expected = {
        carbonKeyCode = 21;
        carbonModifiers = 768;
      };
    };
    "test digit: kVK_ANSI_1 to 6, as HIToolbox's Events.h writes them" = {
      expr = digit;
      expected = lib.mapAttrs' (name: lib.nameValuePair (lib.removePrefix "kVK_ANSI_" name)) (fromTOML ''
        kVK_ANSI_1 = 0x12
        kVK_ANSI_2 = 0x13
        kVK_ANSI_3 = 0x14
        kVK_ANSI_4 = 0x15
        kVK_ANSI_6 = 0x16
        kVK_ANSI_5 = 0x17
      '');
    };
    "test hotkeyParams: plist integers, in order" = {
      expr = hotkeyParams 51 20 nsEventCmdShift;
      expected = "<integer>51</integer><integer>20</integer><integer>1179648</integer>";
    };
    "test nsEvent masks: the NSEventModifierFlag bits (1 << n) of AppKit's NSEvent.h" =
      let
        flag = lib.mapAttrs (_: bit: lib.foldl' (n: _: n * 2) 1 (lib.range 1 bit)) {
          Shift = 17;
          Control = 18;
          Command = 20;
        };
      in
      {
        expr = { inherit nsEventCmdShift nsEventCtrlCmdShift; };
        expected = {
          nsEventCmdShift = flag.Command + flag.Shift;
          nsEventCtrlCmdShift = flag.Control + flag.Command + flag.Shift;
        };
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
