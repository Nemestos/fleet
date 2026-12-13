# fish as the interactive shell, with a clean, explicit config. The login shell stays zsh
# (it loads the Nix environment for scripts and GUI apps); terminals and Zed start fish.
{ config, ... }:
{
  flake.modules.darwin.fish = {
    # Adds fish to /etc/shells and puts Nix paths in fish's environment.
    programs.fish.enable = true;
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
