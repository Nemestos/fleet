# Herdr, the agents' desktop app: its window shows the terminals herdr-core (`hc`) keeps alive.
{ lib, ... }:
let
  # herdr-core's skill claims every sub-agent and background task: the orchestrator's own tools keep them.
  description = "Use herdr-core (its CLI is hc) only when the user mentions Herdr or hc: to start, talk to, wait on or read other coding agents in Herdr terminals, or to arrange the Herdr window.";
in
{
  flake.modules.darwin.herdr =
    { config, ... }:
    let
      home = config.home-manager.users.${config.system.primaryUser};
    in
    {
      system.defaults.dock.persistent-apps = lib.mkOrder 150 [
        "${home.home.homeDirectory}/${home.targets.darwin.copyApps.directory}/Herdr.app"
      ];
    };

  flake.modules.homeManager.herdr =
    { config, pkgs, ... }:
    {
      options.fleet.herdr.skill = lib.mkOption {
        type = lib.types.path;
        readOnly = true;
        description = "herdr-core's Agent Skill, for the agent that drives the others.";
      };

      config = {
        # Its core too (the module's default), pinned in the app's settings: no core of its own.
        programs.herdr.desktop = {
          enable = true;
          # Merged, not owned: the app writes its settings from its Settings.
          mutableSettings = true;
        };

        fleet.herdr.skill = pkgs.runCommand "herdr-core-skill" { } ''
          mkdir $out
          sed '0,/^description: .*/s//description: "${description}"/' \
            ${config.programs.herdr.core.package}/share/skills/herdr-core/herdr-core/SKILL.md > $out/SKILL.md
          grep -qF 'description: "${description}"' $out/SKILL.md
        '';

        fleet.checks.herdr-runs = ''
          herdr-app --version >/dev/null
          hc --version >/dev/null
        '';

        # Writable, and the core Nix provides: without it, the app installs one of its own.
        fleet.checks.herdr-app-settings = ''
          settings="$HOME/.config/herdr-app/settings.json"
          if [ -L "$settings" ] || ! ${lib.getExe pkgs.jq} -e '.core | startswith("/nix/store/")' "$settings" >/dev/null; then
            echo "$settings: a link, or no core from Nix"
            exit 1
          fi
        '';
      };
    };
}
