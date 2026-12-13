{
  flake.modules.darwin.one-password = {
    nixpkgs.config.allowUnfreePackages = [
      "1password"
      "1password-cli"
    ];
    programs = {
      _1password-gui.enable = true;
      _1password.enable = true;
    };
  };

  flake.modules.homeManager.one-password =
    { config, ... }:
    {
      # SSH agent socket at a path without spaces, as 1Password recommends.
      home.file.".1password/agent.sock".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock";

      # Keys stay in 1Password: its agent serves them, it signs commits.
      programs.ssh.settings."*".IdentityAgent = "~/.1password/agent.sock";
      programs.git.signing.signer = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
    };
}
