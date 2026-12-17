{ config, lib, ... }:
let
  inherit (config.flake.meta) owner;
in
{
  flake.modules.darwin.one-password = {
    # A cask: once the app updates itself, macOS forbids nix-darwin's copy to overwrite it.
    homebrew.casks = [ "1password" ];
    system.defaults.dock.persistent-apps = lib.mkOrder 500 [ "/Applications/1Password.app" ];
    nixpkgs.config.allowUnfreePackages = [ "1password-cli" ];
    programs._1password.enable = true;
  };

  flake.modules.homeManager.one-password =
    { config, ... }:
    {
      assertions = [
        {
          assertion = config.programs.ssh.enable;
          message = "one-password: needs the ssh feature (its SSH agent).";
        }
        {
          assertion = owner.sshPublicKey == null || config.programs.git.enable;
          message = "one-password: needs the git feature (commit signing).";
        }
      ];

      # SSH agent socket at a path without spaces, as 1Password recommends.
      home.file.".1password/agent.sock".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock";

      # Keys stay in 1Password: its agent serves them, it signs commits.
      programs.ssh.settings."*".IdentityAgent = "~/.1password/agent.sock";
      programs.git.signing = lib.mkIf (owner.sshPublicKey != null) {
        format = "ssh";
        key = owner.sshPublicKey;
        signer = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
        signByDefault = true;
        allowedSigners = ''${owner.email} namespaces="git" ${owner.sshPublicKey}'';
      };
      # --global: the user's default, whatever repository the check runs in.
      fleet.checks.one-password-commit-signing = lib.mkIf (owner.sshPublicKey != null) ''
        git=${lib.getExe config.programs.git.package}
        sign=$($git config --global --get commit.gpgsign || true)
        format=$($git config --global --get gpg.format || true)
        if [ "$sign" != true ] || [ "$format" != ssh ]; then
          echo "commit.gpgsign=$sign gpg.format=$format"
          exit 1
        fi
      '';
    };
}
