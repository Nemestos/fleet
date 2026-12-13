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
