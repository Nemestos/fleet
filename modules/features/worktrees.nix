# Parallel work: one git worktree per task, each with its own Claude Code, in its own Ghostty tab.
# Worktrunk (`wt`) manages the worktrees; `ghostty-tab` opens a tab or split through Ghostty's
# AppleScript dictionary (Ghostty 1.3+).
{
  flake.modules.homeManager.worktrees =
    { pkgs, ... }:
    let
      # ghostty-tab [--split] DIR [COMMAND]: a tab in the front window (a window if there is none),
      # or a split to the right with --split, opened in DIR, where COMMAND is typed into the shell.
      # Typed rather than run, so it gets the login shell's full environment (direnv included).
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
      home.packages = [ ghostty-tab ];

      programs.worktrunk = {
        enable = true; # `wt`, with the fish integration that lets `wt switch` change directory
        settings = {
          skip-shell-integration-prompt = true;
          # User hooks need no approval, which Claude Code's worktree hook cannot prompt for.
          projects."github.com/Nemestos/fleet" = {
            # Without the devShell's generated .pre-commit-config.yaml, `git commit` fails.
            pre-start.devshell = "direnv allow && direnv exec . true";
            pre-merge.check = "nix flake check";
          };
        };
        # Claude Code's own worktrees (`claude -w`, agents' `isolation: worktree`) go through `wt`,
        # `wt list` shows 🤖 (working) / 💬 (waiting) per branch.
        claudeCodeIntegration.enable = true;
      };

      programs.fish = {
        shellAbbrs = {
          wl = "wt list";
          wsc = "wt switch --create -x claude"; # here: new branch + worktree, then Claude
          wr = "wt remove"; # the worktree, and its branch once merged
          wm = "wt merge"; # into the default branch: squash, rebase, merge, clean up
        };

        functions =
          let
            # The worktree (created if needed, branch too) opened by ghostty-tab, Claude Code
            # started there, with the remaining arguments as its first prompt.
            open = flag: ''
              if not set -q argv[1]
                  echo "usage: $(status function) BRANCH [PROMPT...]" >&2
                  return 2
              end
              set -l create --create
              git show-ref --quiet --verify refs/heads/$argv[1]; and set create
              set -l cmd claude
              set -q argv[2]; and set cmd "claude $(string escape -- "$argv[2..]")"
              wt switch $create $argv[1] --no-cd -x ghostty-tab -- ${flag} '{{ worktree_path }}' $cmd
            '';
          in
          {
            wtab = {
              description = "Worktree in a new Ghostty tab, with Claude Code: wtab BRANCH [PROMPT...]";
              body = open "";
            };
            wsplit = {
              description = "Worktree in a Ghostty split, with Claude Code: wsplit BRANCH [PROMPT...]";
              body = open "--split";
            };
          };
      };
    };
}
