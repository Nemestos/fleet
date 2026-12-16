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
}
