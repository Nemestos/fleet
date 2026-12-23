{ inputs, ... }:
{
  flake-file.inputs.claude-hud = {
    url = "github:jarrodwatts/claude-hud";
    flake = false;
  };

  den.aspects.claude-code.status-line.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      colors = config.lib.stylix.colors.withHashtag;

      settings = {
        display = {
          showEffortLevel = true;
          sevenDayThreshold = 0;
          showTools = true;
          showAgents = true;
          showTodos = true;
        };
        colors = {
          context = colors.base0B;
          usage = colors.base0D;
          warning = colors.base0A;
          usageWarning = colors.base09;
          usageCaution = colors.base0A;
          critical = colors.base08;
          model = colors.base0D;
          project = colors.base06;
          git = colors.base0E;
          gitBranch = colors.base0B;
          label = colors.base04;
        };
      };

      settingsFile = pkgs.writeText "claude-hud-config.json" (builtins.toJSON settings);

      statusLine = pkgs.writeShellScript "claude-hud-status-line" ''
        # Claude Code pads the status line by 2 columns on each side.
        export COLUMNS=$((''${COLUMNS:-80} - 4))
        exec ${lib.getExe pkgs.nodejs} ${inputs.claude-hud}/hud.mjs
      '';
    in
    {
      programs.claude-code.settings.statusLine = {
        type = "command";
        command = "${statusLine}";
      };

      # The HUD refuses a symlinked config, so `home.file` does not work here.
      home.activation.claudeHudConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        run install -D -m 600 ${settingsFile} "$HOME/.claude/plugins/claude-hud/config.json"
      '';
    };
}
