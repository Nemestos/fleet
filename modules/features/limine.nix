{
  den.aspects.limine.nixos.boot.loader = {
    efi.canTouchEfiVariables = true;
    limine = {
      enable = true;
      maxGenerations = 1;
      # The keys are only enrolled when they are created, with the firmware in Setup Mode.
      secureBoot = {
        enable = true;
        autoGenerateKeys = true;
        autoEnrollKeys.enable = true;
      };
    };
  };
}
