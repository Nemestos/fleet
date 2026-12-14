# Claude Code's status line: ccstatusline (pkgs/, through the packages feature), one powerline
# segment per value with its Nerd Font icon: folder, branch, model, effort, context used, then the
# 5-hour and weekly limits with the time to their reset, from what Claude Code passes on stdin.
{ lib, ... }:
let
  # Nerd Font icons are private-use code points, unreadable as literals: written as JSON escapes.
  glyph = escape: builtins.fromJSON ''"${escape}"'';

  # A segment: its icon, joined to the value it labels, then its widgets, on one background.
  segment =
    name: background: icon: widgets:
    lib.imap0
      (
        i: attrs:
        {
          id = "${name}-${toString i}";
          backgroundColor = background;
        }
        // attrs
      )
      (
        [
          {
            type = "custom-symbol";
            customSymbol = "${glyph icon} ";
            merge = "no-padding";
          }
        ]
        ++ map (attrs: { rawValue = true; } // attrs) widgets
      );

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
in
{
  flake.modules.homeManager.claude-statusline =
    { pkgs, ... }:
    let
      # Read-only in the store: ccstatusline only reads it to render. Its TUI saves elsewhere:
      # `nix run .#ccstatusline -- --config /tmp/ccstatusline.json` to try a layout, then port it here.
      settings = pkgs.writeText "ccstatusline.json" (
        builtins.toJSON {
          version = 4;
          # ANSI colour names, so they follow the terminal's palette: Ghostty's Gruvbox, light or dark.
          colorLevel = 1;
          overrideForegroundColor = "black";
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
      # Re-run each minute so the reset countdowns move while idle.
      programs.claude-code.settings.statusLine = {
        type = "command";
        command = "${lib.getExe pkgs.ccstatusline} --config ${settings}";
        refreshInterval = 60;
      };
      # Worktrunk's Claude Code integration would set its own status line (inert without worktrunk).
      programs.worktrunk.claudeCodeIntegration.statusLine = false;

      # The command Claude Code really reads (settings.json is merged, not owned), on a sample
      # payload that carries the limits, so nothing is fetched.
      fleet.checks.claude-statusline-renders = ''
        command=$(${lib.getExe pkgs.jq} -r .statusLine.command "$HOME/.claude/settings.json")
        line=$(sh -c "$command" <<'EOF'
        {"cwd": "/tmp", "workspace": {"current_dir": "/tmp"}, "model": {"display_name": "fleet-verify"},
         "rate_limits": {"five_hour": {"used_percentage": 1}, "seven_day": {"used_percentage": 1}}}
        EOF
        )
        if [[ "$line" != *fleet-verify* ]]; then
          echo "rendered: $line"
          exit 1
        fi
      '';
    };

  flake.tests.claude-statusline = {
    "test glyph decodes a surrogate pair to one 4-byte character" = {
      expr = builtins.stringLength (glyph "\\udb81\\udea9");
      expected = 4;
    };
    "test segment: icon first, unpadded, then raw widgets, one background, numbered ids" = {
      expr = segment "git" "bgGreen" "\\ue725" [ { type = "git-branch"; } ];
      expected = [
        {
          id = "git-0";
          backgroundColor = "bgGreen";
          type = "custom-symbol";
          customSymbol = "${glyph "\\ue725"} ";
          merge = "no-padding";
        }
        {
          id = "git-1";
          backgroundColor = "bgGreen";
          type = "git-branch";
          rawValue = true;
        }
      ];
    };
    "test segment: a widget's own attributes win" = {
      expr = (lib.last (segment "s" "bgBlue" "\\uf07c" [ { rawValue = false; } ])).rawValue;
      expected = false;
    };
    "test withReset: usage, separator, then reset timer" = {
      expr = map (w: w.type) (withReset "weekly-usage" "weekly-reset-timer");
      expected = [
        "weekly-usage"
        "custom-text"
        "weekly-reset-timer"
      ];
    };
  };
}
