{ config, ... }:
let
  inherit (config.flake.meta) owner;
in
{
  flake.modules.darwin.fish =
    { config, pkgs, ... }:
    {
      programs.fish.enable = true;
      users.users.${owner.username}.shell = pkgs.fish;
      # nix-darwin only applies a shell to the users it manages: without this, nothing happens.
      assertions = [
        {
          assertion = builtins.elem owner.username config.users.knownUsers;
          message = "fish: ${owner.username} must be in users.knownUsers (the owner feature) for its login shell to be set.";
        }
      ];
    };

  flake.modules.homeManager.fish.fleet.checks.fish-login-shell = ''
    shell=$(/usr/bin/dscl . -read "/Users/$USER" UserShell)
    if [ "''${shell##*/}" != fish ]; then
      echo "$shell"
      exit 1
    fi
  '';

  flake.modules.homeManager.fish.programs = {
    fish = {
      enable = true;
      interactiveShellInit = "set -g fish_greeting";
    };

    starship.enable = true;
    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    zoxide.enable = true;
    fzf.enable = true;
    eza = {
      enable = true;
      git = true;
    };
    bat.enable = true;
  };
}
