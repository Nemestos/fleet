{
  # Determinate Nix manages Nix and /etc/nix/nix.conf.
  flake.modules.darwin.nix.nix.enable = false;

  # The fleet workflow: nh builds, shows what changes (nvd), then activates with sudo.
  flake.modules.homeManager.nix =
    { config, pkgs, ... }:
    let
      inherit (config.programs.nh) flake;

      # The machine has one configuration and every activation replaces it whole: one made from a
      # worktree reverts what other branches activated (and uninstalls their casks). So it is only
      # ever applied from the main checkout, clean, on main: each activation then contains the
      # previous ones. Worktrees build (`nh darwin build`), merge, and the result is applied here.
      fleet-switch = pkgs.writeShellApplication {
        name = "fleet-switch";
        runtimeInputs = [
          pkgs.git
          config.programs.nh.package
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
          if ! /usr/bin/lockf -k -s -t 0 "$lock" true; then
            echo "fleet-switch: another activation is running, waiting for it…" >&2
          fi
          /usr/bin/lockf -k "$lock" nh darwin switch "$flake" "$@"

          # The generation just activated checks itself (the verify feature), if it has checks.
          verify=/etc/profiles/per-user/$USER/bin/fleet-verify
          if [ -x "$verify" ]; then
            "$verify"
          fi
        '';
      };
    in
    {
      programs.nh = {
        enable = true;
        flake = "${config.home.homeDirectory}/dev/fleet"; # NH_FLAKE
      };

      home.packages = [ fleet-switch ];

      programs.fish = {
        shellAbbrs = {
          rebuild = "fleet-switch"; # apply main as it is
          nix-clean = "nh clean all --keep 5 --keep-since 14d"; # old generations, then the store
          nix-upgrade = "sudo determinate-nixd upgrade"; # Nix itself
        };

        functions = {
          rebuild-pull = {
            description = "Pull the fleet (merged weekly flake.lock PR), then apply it";
            body = "git -C $NH_FLAKE pull --ff-only; and fleet-switch";
          };

          upgrade = {
            description = "Update every flake input, apply, commit flake.lock, upgrade casks";
            body = ''
              git -C $NH_FLAKE pull --ff-only
              and fleet-switch --update
              or return
              if not git -C $NH_FLAKE diff --quiet -- flake.lock
                  git -C $NH_FLAKE commit -m "flake.lock: update" -- flake.lock
              end
              brew upgrade --cask
            '';
          };
        };
      };
    };
}
