# One worktree per task (worktrunk), each with its coding agent in its own Herdr tab.
{ config, ... }:
let
  inherit (config.flake.meta) owner;
in
{
  flake.modules.homeManager.worktrees =
    { config, ... }:
    let
      agent = config.fleet.codingAgent.command;
    in
    {
      assertions = [
        {
          assertion = config.programs.herdr.desktop.enable;
          message = "worktrees: needs the herdr feature (wtab).";
        }
      ];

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

        # The remaining arguments are the agent's first message. direnv exec: the worktree's devShell.
        functions.wtab = {
          description = "Worktree in a new Herdr tab, with the coding agent: wtab BRANCH [PROMPT...]";
          body = ''
            if not set -q argv[1]
                echo "usage: wtab BRANCH [PROMPT...]" >&2
                return 2
            end
            set -l create --create
            git show-ref --quiet --verify refs/heads/$argv[1]; and set create
            set -l task
            set -q argv[2]; and set task --task "$argv[2..]"
            wt switch $create $argv[1] --no-cd -x herdr-app -- do tab.new --name $argv[1] \
                --folder '{{ worktree_path }}' --argv '${
                  builtins.toJSON [
                    "direnv"
                    "exec"
                    "."
                    agent
                  ]
                }' $task
          '';
        };
      };
    };
}
