{ den, ... }:
{
  den.aspects.fish = {
    # nix-darwin cannot change the login shell of an account it did not create:
    # run `chsh -s /run/current-system/sw/bin/fish` once on a Mac.
    includes = [ (den.batteries.user-shell "fish") ];

    provides.to-hosts = {
      os.programs.fish.useBabelfish = true;

      # In login shells, macOS puts /usr/bin back in front of the Nix profiles.
      darwin.programs.fish.loginShellInit = ''
        for profile in (string split " " $NIX_PROFILES)
          fish_add_path --move --prepend --path $profile/bin
        end
      '';
    };

    homeManager =
      { host, ... }:
      {
        programs.fish = {
          interactiveShellInit = "set -g fish_greeting";

          functions = {
            multicd = "echo cd (string repeat -n (math (string length -- $argv[1]) - 1) ../)";
            last_history_item = "echo $history[1]";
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
