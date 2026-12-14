{ withSystem, ... }:
{
  flake.modules.darwin.claude-code = {
    nixpkgs.config.allowUnfreePackages = [ "claude-code" ];
    # The desktop app; its cask, as nixpkgs has none for macOS. Claude Code comes from nixpkgs.
    homebrew.casks = [ "claude" ];
  };

  flake.modules.homeManager.claude-code =
    { lib, pkgs, ... }:
    let
      ccstatusline = withSystem pkgs.stdenv.hostPlatform.system (
        { config, ... }: config.packages.ccstatusline
      );

      # Nerd Font icons are private-use code points, unreadable as literals: written as JSON escapes.
      glyph = escape: builtins.fromJSON ''"${escape}"'';

      # A powerline segment: its icon, then its widgets, on one background. Colours are ANSI
      # names (colorLevel 1), so they follow the terminal's palette: Ghostty's Gruvbox, light or dark.
      segment =
        name: background: icon: widgets:
        let
          widget =
            id: attrs:
            {
              inherit id;
              color = "black";
              backgroundColor = background;
            }
            // attrs;
        in
        [
          (widget "${name}-icon" {
            type = "custom-symbol";
            customSymbol = "${glyph icon} ";
            merge = "no-padding"; # joined to the value it labels
          })
        ]
        ++ lib.imap0 (i: attrs: widget "${name}-${toString i}" ({ rawValue = true; } // attrs)) widgets;

      # A usage percent and the time left before its window resets: `44% · 3hr 3m`.
      withReset = usage: reset: [
        {
          type = usage;
          merge = "no-padding";
        }
        {
          type = "custom-text";
          customText = " · ";
          merge = "no-padding";
        }
        { type = reset; }
      ];

      # Read-only in the store: ccstatusline only reads it to render. Its TUI saves elsewhere:
      # `nix run .#ccstatusline -- --config /tmp/ccstatusline.json` to try a layout, then port it here.
      settings = pkgs.writeText "ccstatusline.json" (
        builtins.toJSON {
          version = 4;
          colorLevel = 1;
          defaultPadding = " ";
          numberFormat.percent.style = "whole";
          powerline.enabled = true;
          # Installed by Nix: no self-update or install prompts.
          installation = {
            method = "self-managed";
            packageManager = "unknown";
          };
          lines = [
            (lib.concatLists [
              (segment "dir" "bgBlue" "\\uf07c" [
                {
                  type = "current-working-dir";
                  metadata.fishStyle = "true";
                }
              ])
              (segment "git" "bgGreen" "\\ue725" [ { type = "git-branch"; } ])
              (segment "model" "bgMagenta" "\\udb81\\udea9" [ { type = "model"; } ])
              (segment "effort" "bgYellow" "\\uf0e7" [ { type = "thinking-effort"; } ])
              (segment "context" "bgCyan" "\\udb82\\uddd1" [ { type = "context-percentage"; } ])
              (segment "block" "bgWhite" "\\udb80\\udd50" (withReset "session-usage" "reset-timer"))
              (segment "week" "bgBrightBlack" "\\udb80\\udced" (withReset "weekly-usage" "weekly-reset-timer"))
            ])
          ];
        }
      );
    in
    {
      programs.claude-code = {
        enable = true;
        # Merged into the writable settings.json, so /config and /effort keep working.
        mutableSettings = true;
        settings = {
          theme = "dark-ansi"; # the terminal's palette: Ghostty's Gruvbox
          outputStyle = "Concise"; # built-in: results first, no preamble or narration
          # ccstatusline: folder, branch, model, effort, context used, then the 5-hour and weekly
          # limits with their reset, from what Claude Code passes on stdin. Re-run each minute so
          # the reset countdowns move while idle.
          statusLine = {
            type = "command";
            command = "${lib.getExe ccstatusline} --config ${settings}";
            refreshInterval = 60;
          };
        };
      };
      # Worktrunk's Claude Code integration would set its own status line (inert without worktrunk).
      programs.worktrunk.claudeCodeIntegration.statusLine = false;
    };
}
