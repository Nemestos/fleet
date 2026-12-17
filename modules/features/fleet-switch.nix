# Applies the fleet to this machine: main only, clean, one activation at a time, then fleet-verify.
{ lib, ... }:
let
  fleetSwitch =
    {
      pkgs,
      nh,
      flake,
      lockf ? "/usr/bin/lockf",
    }:
    pkgs.writeShellApplication {
      name = "fleet-switch";
      runtimeInputs = [
        pkgs.git
        nh
      ];
      text = ''
        flake=${flake}
        branch=$(git -C "$flake" symbolic-ref --quiet --short HEAD || echo "a detached HEAD")
        if [ "$branch" != main ]; then
          echo "fleet-switch: $flake is on $branch, not main: the machine is applied from main only." >&2
          exit 1
        fi
        # Untracked files are outside the flake; intent-to-add (`git add -N`) ones are listed.
        dirty=$(git -C "$flake" status --porcelain --untracked-files=no)
        if [ -n "$dirty" ]; then
          printf 'fleet-switch: %s has uncommitted changes:\n%s\n' "$flake" "$dirty" >&2
          echo "Work in a worktree, merge it into main, then apply main." >&2
          exit 1
        fi

        # Two activations at once would interleave their brew bundle and launchd steps.
        lock=''${XDG_STATE_HOME:-$HOME/.local/state}/fleet/switch.lock
        mkdir -p "$(dirname "$lock")"
        if ! ${lockf} -k -s -t 0 "$lock" true; then
          echo "fleet-switch: another activation is running, waiting for it…" >&2
        fi
        ${lockf} -k "$lock" nh darwin switch "$flake" "$@"

        if command -v fleet-verify >/dev/null; then
          fleet-verify
        else
          echo "fleet-switch: no fleet-verify (the verify feature): the machine is not checked." >&2
        fi
      '';
    };
in
{
  flake.modules.homeManager.fleet-switch =
    { config, pkgs, ... }:
    {
      programs.nh = {
        enable = true;
        flake = "${config.home.homeDirectory}/dev/fleet"; # NH_FLAKE
      };

      home.packages = [
        (fleetSwitch {
          inherit pkgs;
          nh = config.programs.nh.package;
          inherit (config.programs.nh) flake;
        })
      ];

      programs.fish = {
        shellAbbrs.rebuild = "fleet-switch";
        # Updates come through the weekly flake.lock pull request, checked by CI before main.
        functions.rebuild-pull = {
          description = "Pull the fleet (merged weekly flake.lock PR), then apply it";
          body = "git -C $NH_FLAKE pull --ff-only; and fleet-switch";
        };
      };
    };

  # The guards and the hand-off to fleet-verify, with nh, lockf (macOS only) and fleet-verify stubbed.
  perSystem =
    { pkgs, ... }:
    let
      logged = name: pkgs.writeShellScriptBin name ''echo ${name} "$@" >> "$LOG"'';
      lockf = pkgs.writeShellScriptBin "lockf" ''
        echo lockf "$@" >> "$LOG"
        while [[ $1 == -* ]]; do
          if [[ $1 == -t ]]; then shift; fi
          shift
        done
        exec "''${@:2}"
      '';
    in
    {
      checks.fleet-switch-selftest =
        pkgs.runCommand "fleet-switch-selftest"
          {
            nativeBuildInputs = [
              pkgs.git
              (logged "fleet-verify")
              (fleetSwitch {
                inherit pkgs;
                nh = logged "nh";
                flake = "$HOME/fleet"; # expanded when the script runs
                lockf = lib.getExe lockf;
              })
            ];
          }
          ''
            export HOME=$PWD LOG=$PWD/log
            export GIT_AUTHOR_NAME=test GIT_AUTHOR_EMAIL=test@example.com
            export GIT_COMMITTER_NAME=test GIT_COMMITTER_EMAIL=test@example.com
            git init -q -b main fleet
            echo a > fleet/file
            git -C fleet add file
            git -C fleet commit -q -m init

            refuses() {
              if fleet-switch 2> err; then
                echo "fleet-switch applied $1"
                exit 1
              fi
              cat err
              if [ -e "$LOG" ]; then
                echo "fleet-switch ran nh for $1"
                exit 1
              fi
            }

            git -C fleet switch -q -c feature
            refuses "a branch other than main"
            grep -q 'on feature, not main' err

            git -C fleet switch -q main
            echo b > fleet/file
            refuses "uncommitted changes"
            grep -q 'has uncommitted changes' err

            git -C fleet checkout -q file
            touch fleet/untracked
            fleet-switch --dry
            lock=$HOME/.local/state/fleet/switch.lock
            diff - "$LOG" <<EOF
            lockf -k -s -t 0 $lock true
            lockf -k $lock nh darwin switch $HOME/fleet --dry
            nh darwin switch $HOME/fleet --dry
            fleet-verify
            EOF
            touch $out
          '';
    };
}
