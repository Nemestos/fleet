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
