# OpenCode, on the OpenCode Go subscription.
{ config, ... }:
let
  inherit (config.flake.meta.opencodeGo) models;
in
{
  flake.modules.darwin.opencode =
    { config, ... }:
    {
      sops.secrets.opencode-api-key.owner = config.system.primaryUser;
    };

  flake.modules.homeManager.opencode =
    {
      config,
      lib,
      llmAgents,
      osConfig,
      pkgs,
      ...
    }:
    let
      opencode = lib.getExe config.programs.opencode.package;
    in
    {
      fleet.codingAgent.command = lib.mkDefault "opencode";

      # herdr's TUI plugin reports each pane's state and session; its server plugin is OpenCode 1's.
      xdg.configFile = lib.mkIf config.programs.herdr.enable (
        lib.genAttrs [ "opencode/herdr-opencode/tui.js" "opencode/herdr-tui-session.js" ] (file: {
          source = "${config.fleet.herdr.integration "opencode"}/.config/${file}";
        })
      );
      # Layered over cli.json, which OpenCode rewrites from its settings: the pane's TUI reads it.
      home.sessionVariables.OPENCODE_CLI_CONFIG_CONTENT = lib.mkIf config.programs.herdr.enable (
        lib.escape [ "\\" "\"" "$" "`" ] (builtins.toJSON { plugins = [ "./herdr-opencode" ]; })
      );
      # What a herdr pane's login shell gives the TUI.
      fleet.checks.opencode-herdr-plugin = lib.mkIf config.programs.herdr.enable ''
        shell=$(/usr/bin/dscl . -read "/Users/$USER" UserShell | cut -d' ' -f2)
        content=$(env -i HOME="$HOME" USER="$USER" "$shell" -l -c 'printenv OPENCODE_CLI_CONFIG_CONTENT' || true)
        if ! ${lib.getExe pkgs.jq} -e '.plugins | index("./herdr-opencode")' <<<"$content" >/dev/null 2>&1; then
          echo "a login shell's OPENCODE_CLI_CONFIG_CONTENT: $content"
          exit 1
        fi
      '';

      programs.opencode = {
        enable = true;
        package = llmAgents.opencode;
        inherit (config.fleet.codingAgent) skills;
        settings = {
          model = models.strong;
          small_model = models.cheap;
          # Read at each start, not stored: a rotated secret needs no rebuild.
          provider.opencode-go.options.apiKey = "{file:${osConfig.sops.secrets.opencode-api-key.path}}";
          # Nix provides opencode (llm-agents.nix): updates come through flake.lock.
          autoupdate = false;
        };
      };

      # Without a key, opencode lists no opencode-go model.
      fleet.checks.opencode-go-models = ''
        if ! (cd "$HOME" && ${opencode} models --standalone) | grep -q '^${models.strong}$'; then
          echo "opencode does not list ${models.strong}: is the key in the secrets?"
          exit 1
        fi
      '';
    };
}
