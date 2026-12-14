{
  flake.modules.darwin.claude-code = {
    nixpkgs.config.allowUnfreePackages = [ "claude-code" ];
    # The desktop app; its cask, as nixpkgs has none for macOS. Claude Code comes from nixpkgs.
    homebrew.casks = [ "claude" ];
  };

  flake.modules.homeManager.claude-code =
    { lib, pkgs, ... }:
    let
      # claude-powerline (nixpkgs): directory, git, model, effort (✦), context used, then the 5-hour (◱) and
      # weekly (◑) limits with the time to their reset, from the data Claude Code passes on stdin.
      # Written as text: segments render in key order, which a Nix attrset would sort.
      powerlineConfig = pkgs.writeText "claude-powerline.json" ''
        {
          "theme": "gruvbox",
          "display": {
            "style": "powerline",
            "autoWrap": true,
            "lines": [
              {
                "segments": {
                  "directory": { "enabled": true, "style": "fish" },
                  "git": { "enabled": true, "showSha": false, "showOperation": true },
                  "model": { "enabled": true },
                  "thinking": { "enabled": true, "showEnabled": false, "showEffort": true },
                  "context": { "enabled": true, "showPercentageOnly": true, "percentageMode": "used" },
                  "block": { "enabled": true },
                  "weekly": { "enabled": true }
                }
              }
            ]
          }
        }
      '';
    in
    {
      programs.claude-code = {
        enable = true;
        # Merged into the writable settings.json, so /config and /effort keep working.
        mutableSettings = true;
        settings = {
          theme = "dark-ansi"; # the terminal's palette: Ghostty's Gruvbox
          outputStyle = "Concise"; # built-in: results first, no preamble or narration
          statusLine = {
            type = "command";
            command = "${lib.getExe pkgs.claude-powerline} --config=${powerlineConfig}";
          };
        };
      };
      # Worktrunk's Claude Code integration would set its own status line (inert without worktrunk).
      programs.worktrunk.claudeCodeIntegration.statusLine = false;
    };
}
