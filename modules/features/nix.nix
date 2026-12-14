{
  # Determinate Nix manages Nix and /etc/nix/nix.conf.
  flake.modules.darwin.nix.nix.enable = false;

  # The fleet workflow: nh builds, shows what changes (nvd), then activates with sudo.
  flake.modules.homeManager.nix =
    { config, ... }:
    {
      programs.nh = {
        enable = true;
        flake = "${config.home.homeDirectory}/dev/fleet"; # NH_FLAKE
      };

      programs.fish = {
        shellAbbrs = {
          rebuild = "nh darwin switch"; # apply the configuration as it is
          nix-clean = "nh clean all --keep 5 --keep-since 14d"; # old generations, then the store
          nix-upgrade = "sudo determinate-nixd upgrade"; # Nix itself
        };

        functions = {
          rebuild-pull = {
            description = "Pull the fleet (merged weekly flake.lock PR), then apply it";
            body = "git -C $NH_FLAKE pull --ff-only; and nh darwin switch";
          };

          upgrade = {
            description = "Update every flake input, apply, commit flake.lock, upgrade casks";
            body = ''
              git -C $NH_FLAKE pull --ff-only
              and nh darwin switch --update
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
