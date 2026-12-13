# 1Password app and CLI from nixpkgs (nix-darwin copies the app to /Applications), and its
# SSH agent for every connection: keys stay in the vault, each use is approved with Touch ID.
# The agent must be turned on once in the app (Settings → Developer → Use the SSH agent).
{ config, ... }:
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
    home-manager.sharedModules = [ config.flake.modules.homeManager.one-password ];
  };

  flake.modules.homeManager.one-password =
    { config, ... }:
    let
      groupContainers = "${config.home.homeDirectory}/Library/Group Containers";
      agentSocket = "${groupContainers}/2BUA8C4S2C.com.1password/t/agent.sock";
    in
    {
      # Path without spaces, as recommended by 1Password.
      home.file.".1password/agent.sock".source = config.lib.file.mkOutOfStoreSymlink agentSocket;

      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        settings."*".IdentityAgent = "~/.1password/agent.sock";
      };
    };
}
