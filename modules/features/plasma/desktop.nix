{ inputs, ... }:
{
  flake-file.inputs.plasma-manager = {
    url = "github:nix-community/plasma-manager";
    inputs = {
      nixpkgs.follows = "nixpkgs";
      home-manager.follows = "home-manager";
    };
  };

  den.aspects.plasma.desktop = {
    nixos.services = {
      desktopManager.plasma6.enable = true;
      displayManager.plasma-login-manager.enable = true;
    };

    provides.to-users.homeManager = {
      imports = [ inputs.plasma-manager.homeModules.plasma-manager ];
      programs.plasma.enable = true;
    };
  };
}
