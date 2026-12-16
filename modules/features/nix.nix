{ inputs, ... }:
let
  nh-clean = "clean all --keep 5 --keep-since 14d";
in
{
  # Determinate Nix manages Nix and /etc/nix/nix.conf; its module, nix.custom.conf.
  flake.modules.darwin.nix =
    { lib, pkgs, ... }:
    {
      imports = [ inputs.determinate.darwinModules.default ];
      determinateNix = {
        enable = true;
        # llm-agents.nix's packages (Claude Code, omp, ccstatusline), built against its own nixpkgs.
        customSettings = {
          extra-substituters = [ "https://cache.numtide.com" ];
          extra-trusted-public-keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
        };
      };

      # nix-darwin's programs.nh.clean, which asserts nix.enable; home-manager's keeps system generations.
      launchd.daemons.nh-clean = {
        path = [
          "/nix/var/nix/profiles/default/bin"
          "/usr/bin"
          "/bin"
        ];
        command = "${lib.getExe pkgs.nh} ${nh-clean}";
        serviceConfig = {
          StartCalendarInterval = [
            {
              Weekday = 7;
              Hour = 3;
              Minute = 15;
            }
          ];
          WorkingDirectory = "/var/root";
          LowPriorityIO = true;
          ProcessType = "Background";
        };
      };
    };

  flake.modules.homeManager.nix =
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

      fleet.checks.nix-clean-daemon-loaded = ''
        /bin/launchctl print system/org.nixos.nh-clean > /dev/null
      '';

      programs.fish = {
        shellAbbrs = {
          rebuild = "fleet-switch";
          nix-clean = "nh ${nh-clean}";
          nix-upgrade = "sudo determinate-nixd upgrade";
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
