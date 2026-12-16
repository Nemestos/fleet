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
  cmdShift =
    n:
    builtins.toJSON {
      carbonKeyCode = digit.${n};
      carbonModifiers = 256 + 512; # cmdKey + shiftKey
    };

  macCmdShift = 131072 + 1048576;
  macCtrlCmdShift = 262144 + macCmdShift;
  key =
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
        captureAllInOne = cmdShift "5"; # area, fullscreen, window, scrolling, OCR, recording
        captureArea = cmdShift "4";
        captureFullscreen = cmdShift "3";
        captureText = cmdShift "2"; # OCR
        captureAreaToClipboard = cmdShift "1";
        screenshotHistory = cmdShift "6";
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
      # Declared, unlike the app's own "Launch at login" toggle: its shortcuts work only while it runs.
      launchd.agents.capso = {
        enable = true;
        # Listed as "sh" (wait4path wrapper): macOS ignores AssociatedBundleIdentifiers on Apple's /bin/sh.
        config = {
          ProgramArguments = [
            "/usr/bin/open"
            "-g"
            "-a"
            app
          ];
          RunAtLoad = true;
        };
      };

      targets.darwin.defaults."com.awesomemacapps.capso" =
        lib.mapAttrs' (name: lib.nameValuePair "KeyboardShortcuts_${name}") capsoShortcuts
        // {
          exportLocation = "${config.home.homeDirectory}/${screenshots}";
        };
      home.file."${screenshots}/.keep".text = ""; # Capso does not create the folder

      fleet.checks = {
        capso-agent-loaded = ''
          /bin/launchctl print "gui/$(id -u)/org.nix-community.home.capso" > /dev/null
        '';
        capso-export-location = ''
          location=$(/usr/bin/defaults read com.awesomemacapps.capso exportLocation)
          if [ "$location" != "${config.home.homeDirectory}/${screenshots}" ]; then
            echo "exportLocation is $location"
            exit 1
          fi
        '';
      };

      home.activation.disableScreenshotHotkeys = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        ${lib.concatStringsSep "\n" (lib.mapAttrsToList disable screenshotHotkeys)}
        # Applies it without logging out.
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
