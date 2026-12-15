{ config, lib, ... }:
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

      # 1Password's agent signs.
      signing = lib.mkIf (owner.sshPublicKey != null) {
        format = "ssh";
        key = owner.sshPublicKey;
        signByDefault = true;
        allowedSigners = ''${owner.email} namespaces="git" ${owner.sshPublicKey}'';
      };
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
