{
  # The kernel's own it87 driver does not know the IT8665E chip of the ASUS TUF B450-PLUS GAMING.
  den.aspects.motherboard-sensors.nixos =
    { config, ... }:
    {
      boot = {
        extraModulePackages = [ config.boot.kernelPackages.it87 ];
        kernelModules = [ "it87" ];
      };
    };
}
