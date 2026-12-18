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
    let
      inherit (config.fleet) style;
      # Herdr ships no gruvbox: its themes are Ghostty's, from Ghostty's own files.
      themes.gruvbox = {
        light = "Gruvbox Light";
        dark = "Gruvbox Dark";
      };
      themeName = ghosttyName: lib.toLower (lib.replaceStrings [ " " ] [ "-" ] ghosttyName);
      herdrTheme =
        ghosttyName:
        pkgs.runCommand "herdr-theme-${themeName ghosttyName}.json" { nativeBuildInputs = [ pkgs.jq ]; } ''
          jq -Rs '
            def byte: ascii_downcase | explode | reduce .[] as $c (0; . * 16 + if $c >= 97 then $c - 87 else $c - 48 end);
            def hex: [(. / 16 | floor), (. % 16)] | map(if . < 10 then . + 48 else . + 87 end) | implode;
            def halfway($a; $b): "#" + ([range(0; 3) | . * 2 + 1 | (($a[.:. + 2] | byte) + ($b[.:. + 2] | byte)) / 2 | floor | hex] | add);
            [splits("\n") | capture("^(?<key>[a-z-]+) = (?<value>.+)$")] as $lines
            | ($lines | map(select(.key != "palette")) | from_entries) as $colors
            | {
                background: $colors.background,
                foreground: $colors.foreground,
                # Herdr only paints behind a selection: one Ghostty inverts would hide its text.
                selection: (if $colors["selection-background"] == $colors.foreground
                  then halfway($colors.background; $colors.foreground)
                  else $colors["selection-background"] end),
                cursor: $colors["cursor-color"],
                ansi: [$lines[] | select(.key == "palette") | .value | capture("^(?<i>[0-9]+)=(?<color>.+)$")]
                  | sort_by(.i | tonumber) | map(.color)
              }
          ' ${lib.escapeShellArg "${pkgs.ghostty-bin}/Applications/Ghostty.app/Contents/Resources/ghostty/themes/${ghosttyName}"} > $out
          jq -e '(.ansi | length) == 16 and .selection != .foreground and ([.background, .foreground, .selection, .cursor, .ansi[]] | all(test("^#[0-9a-f]{6}$")))' $out
        '';
    in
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
          settings = {
            theme = lib.mapAttrs (_: themeName) themes.${style.theme};
            inherit (style) font;
          };
        };

        xdg.configFile = lib.mkIf config.programs.herdr.desktop.enable (
          lib.mapAttrs' (
            _: ghosttyName:
            lib.nameValuePair "herdr-app/themes/${themeName ghosttyName}.json" {
              source = herdrTheme ghosttyName;
            }
          ) themes.${style.theme}
        );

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
