{ inputs, ... }:
let
  nh-clean = "clean all --keep 5 --keep-since 14d";
  # llm-agents.nix's packages (Claude Code, OpenCode, ccstatusline), built against its own nixpkgs.
  numtide = {
    substituter = "https://cache.numtide.com";
    key = "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=";
  };
in
{
  # Determinate Nix manages Nix and /etc/nix/nix.conf; its module, nix.custom.conf.
  flake.modules.darwin.nix =
    { lib, pkgs, ... }:
    {
      imports = [ inputs.determinate.darwinModules.default ];
      determinateNix = {
        enable = true;
        customSettings = {
          extra-substituters = [ numtide.substituter ];
          extra-trusted-public-keys = [ numtide.key ];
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
    { pkgs, ... }:
    {
      # Taken from here, beside the cache that serves them: without it, a feature using them fails to evaluate.
      _module.args.llmAgents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};

      programs.nh.enable = true;

      fleet.checks = {
        nix-clean-daemon-loaded = ''
          /bin/launchctl print system/org.nixos.nh-clean > /dev/null
        '';
        nix-numtide-cache = ''
          nix=/nix/var/nix/profiles/default/bin/nix
          if ! $nix config show substituters | grep -qF ${numtide.substituter}; then
            echo "not a substituter: ${numtide.substituter}"
            exit 1
          fi
          if ! $nix config show trusted-public-keys | grep -qF ${numtide.key}; then
            echo "not a trusted key: ${numtide.key}"
            exit 1
          fi
        '';
      };

      programs.fish.shellAbbrs = {
        nix-clean = "nh ${nh-clean}";
        nix-upgrade = "sudo determinate-nixd upgrade";
      };
    };
}
