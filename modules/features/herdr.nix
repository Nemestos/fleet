# herdr: the coding agents' terminal workspace (tabs, panes, each agent's state).
{ lib, ... }:
let
  themes.gruvbox = "gruvbox";

  # A new tab (or a split to the right) of the current herdr workspace, in DIR, COMMAND typed there.
  herdrTab =
    pkgs: herdr:
    pkgs.writeShellApplication {
      name = "herdr-tab";
      runtimeInputs = [
        herdr
        pkgs.jq
      ];
      text = ''
        mode="tab"
        if [ "''${1:-}" = --split ]; then mode="split"; shift; fi
        if [ $# -lt 1 ]; then echo "usage: herdr-tab [--split] DIR [COMMAND]" >&2; exit 2; fi
        if [ "''${HERDR_ENV:-}" != 1 ]; then echo "herdr-tab: run it from a herdr pane" >&2; exit 1; fi
        dir=$(cd "$1" && pwd)
        if [ "$mode" = split ]; then
          pane=$(herdr pane split --current --direction right --cwd "$dir" --focus | jq -er .result.pane.pane_id)
        else
          pane=$(herdr tab create --workspace "$HERDR_WORKSPACE_ID" --cwd "$dir" --label "$(basename "$dir")" --focus \
            | jq -er .result.root_pane.pane_id)
        fi
        # Typed, not run: the command gets the login shell's environment (direnv included).
        if [ -n "''${2:-}" ]; then herdr pane run "$pane" "$2" >/dev/null; fi
      '';
    };
in
{
  flake.modules.homeManager.herdr =
    { config, pkgs, ... }:
    let
      herdr = config.programs.herdr.package;
    in
    {
      options.fleet.herdr = {
        integration = lib.mkOption {
          type = lib.types.functionTo lib.types.path;
          readOnly = true;
          description = ''
            What `herdr integration install <agent>` writes, laid out as under $HOME: each agent's
            feature links its own files from it.
          '';
        };
        skill = lib.mkOption {
          type = lib.types.path;
          readOnly = true;
          description = "herdr's Agent Skill (`herdr --skill`), for the agent that drives the others.";
        };
      };

      config = {
        fleet.herdr = {
          integration =
            agent:
            pkgs.runCommand "herdr-${agent}-integration" { } ''
              mkdir -p $out/.claude $out/.omp/agent $out/.config/opencode
              HOME=$out XDG_CONFIG_HOME=$out/.config ${lib.getExe herdr} integration install ${agent} >/dev/null
            '';
          skill = pkgs.runCommand "herdr-skill" { } ''
            mkdir $out
            ${lib.getExe herdr} --skill > $out/SKILL.md
          '';
        };

        programs.herdr = {
          enable = true;
          settings = {
            onboarding = false;
            theme.name = themes.${config.fleet.style.theme};
            # Nix provides herdr: updates come through flake.lock.
            update.version_check = false;
            # Worktrunk makes the worktrees: herdr's own would skip its hooks (the devShell).
            keys.new_worktree = "";
          };
        };

        home.packages = [ (herdrTab pkgs herdr) ];

        fleet.checks.herdr-runs = ''
          herdr --version >/dev/null
        '';
      };
    };

  perSystem =
    { pkgs, ... }:
    {
      checks.herdr-tab-selftest =
        let
          # Logs its arguments; answers as herdr's API does.
          fakeHerdr = pkgs.writeShellScriptBin "herdr" ''
            echo "herdr $*" >> "$LOG"
            case "$1 $2" in
              "tab create") echo '{"result":{"root_pane":{"pane_id":"w1:p7"}}}' ;;
              "pane split") echo '{"result":{"pane":{"pane_id":"w1:p8"}}}' ;;
            esac
          '';
        in
        pkgs.runCommand "herdr-tab-selftest" { nativeBuildInputs = [ (herdrTab pkgs fakeHerdr) ]; } ''
            export LOG=$PWD/log HERDR_ENV=1 HERDR_WORKSPACE_ID=w1
            mkdir -p work/tree

            herdr-tab work/tree 'agent "a prompt"'
            herdr-tab --split work/tree
            expected="herdr tab create --workspace w1 --cwd $PWD/work/tree --label tree --focus
          herdr pane run w1:p7 agent \"a prompt\"
          herdr pane split --current --direction right --cwd $PWD/work/tree --focus"
            if [ "$(cat "$LOG")" != "$expected" ]; then
              echo "herdr-tab called:"; cat "$LOG"; exit 1
            fi

            if HERDR_ENV= herdr-tab work/tree 2> err; then echo "herdr-tab ran outside herdr"; exit 1; fi
            grep -q "from a herdr pane" err
            touch $out
        '';
    };
}
