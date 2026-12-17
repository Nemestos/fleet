# One worktree per task (worktrunk), each with its coding agent in its own Ghostty tab.
{ config, ... }:
let
  inherit (config.flake.meta) owner;
in
{
  flake.modules.homeManager.worktrees =
    { config, pkgs, ... }:
    let
      agent = config.fleet.codingAgent.command;

      # COMMAND is typed, not run, so it gets the login shell's environment (direnv included).
      ghostty-tab = pkgs.writeShellApplication {
        name = "ghostty-tab";
        text = ''
          mode="tab"
          if [ "''${1:-}" = --split ]; then mode="split"; shift; fi
          if [ $# -lt 1 ]; then echo "usage: ghostty-tab [--split] DIR [COMMAND]" >&2; exit 2; fi
          dir=$(cd "$1" && pwd)
          /usr/bin/osascript - "$mode" "$dir" "''${2:-}" <<'EOF'
          on run argv
            set {mode, dir, cmd} to argv
            tell application "Ghostty"
              set cfg to new surface configuration
              set initial working directory of cfg to dir
              if cmd is not "" then set initial input of cfg to cmd & linefeed
              if (count of windows) is 0 then
                new window with configuration cfg
              else if mode is "split" then
                split (focused terminal of selected tab of front window) direction right with configuration cfg
              else
                new tab in front window with configuration cfg
              end if
              activate
            end tell
          end run
          EOF
        '';
      };
    in
    {
      assertions = [
        {
          assertion = config.programs.ghostty.enable;
          message = "worktrees: needs the ghostty feature (wtab, wsplit).";
        }
      ];

      home.packages = [ ghostty-tab ];

      # The devShell hook below runs it.
      programs.direnv.enable = true;

      programs.worktrunk = {
        enable = true;
        settings = {
          skip-shell-integration-prompt = true;
          # User hooks need no approval, which an agent's worktree hook cannot prompt for.
          projects.${owner.repo} = {
            # Without the devShell's generated .pre-commit-config.yaml, `git commit` fails.
            pre-start.devshell = "direnv allow && direnv exec . true";
            pre-merge.check = "nix flake check";
          };
        };
      };

      programs.fish = {
        shellAbbrs = {
          wl = "wt list";
          wsc = "wt switch --create -x ${agent}"; # here: new branch + worktree, then the agent
          wr = "wt remove";
          wm = "wt merge";
        };

        functions =
          let
            # The remaining arguments are the agent's first prompt.
            open = flag: ''
              if not set -q argv[1]
                  echo "usage: $(status function) BRANCH [PROMPT...]" >&2
                  return 2
              end
              set -l create --create
              git show-ref --quiet --verify refs/heads/$argv[1]; and set create
              set -l cmd ${agent}
              set -q argv[2]; and set cmd "${agent} $(string escape -- "$argv[2..]")"
              wt switch $create $argv[1] --no-cd -x ghostty-tab -- ${flag} '{{ worktree_path }}' $cmd
            '';
          in
          {
            wtab = {
              description = "Worktree in a new Ghostty tab, with the coding agent: wtab BRANCH [PROMPT...]";
              body = open "";
            };
            wsplit = {
              description = "Worktree in a Ghostty split, with the coding agent: wsplit BRANCH [PROMPT...]";
              body = open "--split";
            };
          };
      };
    };
}
