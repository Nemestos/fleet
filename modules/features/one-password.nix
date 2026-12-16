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
    };
}
