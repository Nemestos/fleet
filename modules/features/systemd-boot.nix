{
  den.aspects.systemd-boot.nixos.boot.loader = {
    efi.canTouchEfiVariables = true;
    systemd-boot = {
      enable = true;
      # Each kernel takes space on the 1 GB boot partition.
      configurationLimit = 10;
    };
  };
}
