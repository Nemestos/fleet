# home-manager as a nix-darwin module, for the owner. Features add their home-manager modules
# with `home-manager.sharedModules`; the host sets `home.stateVersion`.
{ config, inputs, ... }:
let
  inherit (config.flake.meta) owner;
in
{
  flake.modules.darwin.home-manager = {
    imports = [ inputs.home-manager.darwinModules.home-manager ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "backup";
      overwriteBackup = true;
      users.${owner.username} = { };
    };
  };
}
