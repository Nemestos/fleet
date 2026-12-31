{
  den.aspects.nix-shortcuts.homeManager =
    { host, ... }:
    {
      programs.fish = {
        functions = {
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
}
