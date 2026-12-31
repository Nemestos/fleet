{
  # Wine only opens /dev/ntsync, which does not load the module.
  den.aspects.ntsync.nixos.boot.kernelModules = [ "ntsync" ];
}
