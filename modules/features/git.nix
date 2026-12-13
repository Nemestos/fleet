# Git with the owner's identity, a global ignore for Finder's .DS_Store files, and short fish
# abbreviations (ignored without fish).
{ config, ... }:
let
  inherit (config.flake.meta) owner;
in
{
  flake.modules.homeManager.git.programs = {
    git = {
      enable = true;
      settings = {
        user = {
          inherit (owner) name email;
        };
        init.defaultBranch = "main";
        pull.rebase = true;
      };
      ignores = [ ".DS_Store" ];
    };

    fish.shellAbbrs = {
      g = "git";
      gs = "git status";
      gd = "git diff";
      gc = "git commit";
      gp = "git push";
    };
  };

  flake.modules.darwin.git.home-manager.sharedModules = [ config.flake.modules.homeManager.git ];
}
