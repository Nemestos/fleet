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
      ...
    }:
    let
      opencode = lib.getExe config.programs.opencode.package;
    in
    {
      fleet.codingAgent.command = lib.mkDefault "opencode";

      # The roles herdr-core's skill offers the orchestrator: `hc run --bg reviewer "<scope>"`.
      xdg.configFile = lib.mkIf config.programs.herdr.desktop.enable {
        "herdr-core/templates/reviewer.md".text = ''
          ---
          description: Read-only review of the scope given; findings only, most severe first.
          command: opencode
          ---
          Review only the scope in the task, reading the code before any finding. Change no file and
          start no agent. Report each finding with its path:line, the problem and a fix.
        '';
        "herdr-core/templates/implementer.md".text = ''
          ---
          description: Makes one scoped change, in the files the task names only.
          command: opencode
          ---
          Make only the change in the task, in the files it names, and start no agent. Then run the
          project's checks and report what changed and their result.
        '';
      };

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
