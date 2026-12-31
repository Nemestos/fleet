{ den, ... }:
{
  den.aspects.fish = {
    includes = [ (den.batteries.user-shell "fish") ];

    provides.to-hosts = {
      os.programs.fish.useBabelfish = true;

      # In login shells, macOS puts /usr/bin back in front of the Nix profiles:
      # https://github.com/nix-darwin/nix-darwin/issues/122
      darwin.programs.fish.loginShellInit = ''
        for profile in (string split " " $NIX_PROFILES)
          fish_add_path --move --prepend --path $profile/bin
        end
      '';
    };

    homeManager =
      { host, ... }:
      {
        stylix.targets.fish.enable = true;

        programs.fish = {
          interactiveShellInit = "set -g fish_greeting";

          functions = {
            multicd = "echo cd (string repeat -n (math (string length -- $argv[1]) - 1) ../)";
            last_history_item = "echo $history[1]";
            nup = {
              description = "Update the inputs, switch, then commit and push flake.lock";
              body = ''
                cd ~/fleet
                and git pull --ff-only
                and nix flake update
                and nix run .#${host.name} -- switch
                or return

                if not git diff --quiet HEAD -- flake.lock
                  git commit --message "build: update flake inputs" -- flake.lock
                  or return
                end
                git push
              '';
            };
          };

          shellAbbrs = {
            dotdot = {
              regex = "^\\.\\.+$";
              function = "multicd";
            };
            "!!" = {
              position = "anywhere";
              function = "last_history_item";
            };
            L = {
              position = "anywhere";
              expansion = "| less";
            };
            G = {
              position = "anywhere";
              expansion = "| grep -i '%'";
              setCursor = true;
            };

            md = "mkdir -p";

            nd = "nix develop";
            nf = "nix fmt";
            nfc = "nix flake check";
            nfu = "nix flake update";
            nr = {
              expansion = "nix run nixpkgs#%";
              setCursor = true;
            };
            ns = {
              expansion = "nix shell nixpkgs#%";
              setCursor = true;
            };
            nrb = "nix run .#${host.name}";
            nrs = "nix run .#${host.name} -- switch";
          };
        };
      };
  };
}
