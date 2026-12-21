{ den, ... }:
{
  den.aspects.fish = {
    # Enables fish for the OS and Home Manager, and makes it the login shell.
    # nix-darwin ignores the login shell of accounts it did not create: on a
    # Mac, run `chsh -s /run/current-system/sw/bin/fish` once.
    includes = [ (den.batteries.user-shell "fish") ];

    provides.to-hosts = {
      # Translates the environment at build time instead of at every startup.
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
            # `...` becomes `cd ../../`, and so on.
            dotdot = {
              regex = "^\\.\\.+$";
              function = "multicd";
            };
            "!!" = {
              position = "anywhere";
              function = "last_history_item";
            };
            # `ps aux L` pipes into less, `G` into grep with the cursor in the quotes.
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
            # Run from the fleet directory.
            nrb = "nix run .#${host.name}";
            nrs = "nix run .#${host.name} -- switch";
          };
        };
      };
  };
}
