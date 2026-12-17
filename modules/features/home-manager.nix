{ inputs, ... }:
{
  flake.modules.darwin.home-manager =
    { config, ... }:
    {
      imports = [ inputs.home-manager.darwinModules.home-manager ];

      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "backup";
        overwriteBackup = true;
        users.${config.system.primaryUser} = { };
      };
    };
}
