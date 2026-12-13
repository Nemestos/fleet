{ config, ... }:
let
  inherit (config.flake.meta) owner;
in
{
  flake.modules.darwin.fish =
    { pkgs, ... }:
    {
      programs.fish.enable = true;
      users.users.${owner.username}.shell = pkgs.fish;
    };

  flake.modules.homeManager.fish.programs = {
    fish = {
      enable = true;
      interactiveShellInit = "set -g fish_greeting";
      shellAbbrs.rebuild = "sudo darwin-rebuild switch --flake ~/dev/fleet";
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
