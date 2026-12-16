# Applies the fleet to this machine: main only, clean, one activation at a time, then fleet-verify.
{
  flake.modules.homeManager.fleet-switch =
    { config, pkgs, ... }:
    let
      inherit (config.programs.nh) flake;

      # Main checkout only, clean: an activation from a worktree reverts what others activated.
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
        shellAbbrs.rebuild = "fleet-switch";
        # Updates come through the weekly flake.lock pull request, checked by CI before main.
        functions.rebuild-pull = {
          description = "Pull the fleet (merged weekly flake.lock PR), then apply it";
          body = "git -C $NH_FLAKE pull --ff-only; and fleet-switch";
        };
      };
    };
}
