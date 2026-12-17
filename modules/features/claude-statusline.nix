# Claude Code's status line: ccstatusline, one powerline segment per value, limits with their reset.
{ lib, ... }:
let
  # Nerd Font icons are private-use code points: written as JSON escapes.
  glyph = escape: builtins.fromJSON ''"${escape}"'';

  segment =
    {
      name,
      background,
      icon,
      widgets,
    }:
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

  # `44% · 3hr 3m`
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
    {
      config,
      llmAgents,
      pkgs,
      ...
    }:
    let
      inherit (llmAgents) ccstatusline;
      # Try a layout: `nix run --inputs-from . llm-agents#ccstatusline -- --config /tmp/ccstatusline.json`, then port it here.
      settings = pkgs.writeText "ccstatusline.json" (
        builtins.toJSON {
          version = 4;
          # ANSI names: they follow Ghostty's palette.
          colorLevel = 1;
          overrideForegroundColor = "black";
          defaultPadding = " ";
          numberFormat.percent.style = "whole";
          powerline.enabled = true;
          installation = {
            method = "self-managed";
            packageManager = "unknown";
          };
          lines = [
            (lib.concatLists [
              (segment {
                name = "dir";
                background = "bgBlue";
                icon = "\\uf07c";
                widgets = [
                  {
                    type = "current-working-dir";
                    metadata.fishStyle = "true";
                  }
                ];
              })
              (segment {
                name = "git";
                background = "bgGreen";
                icon = "\\ue725";
                widgets = [ { type = "git-branch"; } ];
              })
              (segment {
                name = "model";
                background = "bgMagenta";
                icon = "\\udb81\\udea9";
                widgets = [ { type = "model"; } ];
              })
              (segment {
                name = "effort";
                background = "bgYellow";
                icon = "\\uf0e7";
                widgets = [ { type = "thinking-effort"; } ];
              })
              (segment {
                name = "context";
                background = "bgCyan";
                icon = "\\udb82\\uddd1";
                widgets = [ { type = "context-percentage"; } ];
              })
              (segment {
                name = "block";
                background = "bgWhite";
                icon = "\\udb80\\udd50";
                widgets = withReset "session-usage" "reset-timer";
              })
              (segment {
                name = "week";
                background = "bgBrightBlack";
                icon = "\\udb80\\udced";
                widgets = withReset "weekly-usage" "weekly-reset-timer";
              })
            ])
          ];
        }
      );
    in
    {
      assertions = [
        {
          assertion = config.programs.claude-code.enable;
          message = "claude-statusline: needs the claude-code feature.";
        }
      ];

      # Each minute, so the reset countdowns move while idle.
      programs.claude-code.settings.statusLine = {
        type = "command";
        command = "${lib.getExe ccstatusline} --config ${settings}";
        refreshInterval = 60;
      };
      programs.worktrunk.claudeCodeIntegration.statusLine = false;

      # The limits in the payload, so nothing is fetched.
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
      expr = segment {
        name = "git";
        background = "bgGreen";
        icon = "\\ue725";
        widgets = [ { type = "git-branch"; } ];
      };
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
      expr =
        (lib.last (segment {
          name = "s";
          background = "bgBlue";
          icon = "\\uf07c";
          widgets = [ { rawValue = false; } ];
        })).rawValue;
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
