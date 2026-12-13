# fish as the owner's login shell, so every terminal (Ghostty, Zed, Terminal.app, ssh) starts it,
# with a clean, explicit config. Scripts keep their own shebang.
{ config, ... }:
let
  inherit (config.flake.meta) owner;
in
{
  flake.modules.darwin.fish =
    { pkgs, ... }:
    {
      # Adds fish to /etc/shells and puts Nix paths in fish's environment.
      programs.fish.enable = true;
      users.users.${owner.username}.shell = pkgs.fish;
      home-manager.sharedModules = [ config.flake.modules.homeManager.fish ];
    };

  flake.modules.homeManager.fish = {
    programs = {
      fish = {
        enable = true;
        interactiveShellInit = ''
          set -g fish_greeting
        '';
        # The host is picked from the hostname; the repo lives in ~/dev/fleet (see README).
        shellAbbrs.rebuild = "sudo darwin-rebuild switch --flake ~/dev/fleet";
      };

      # Integrations are enabled for fish automatically by each module.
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
  };
}
