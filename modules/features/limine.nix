{
  den.aspects.limine.nixos = {
    stylix.targets.limine.enable = true;

    boot.loader = {
      efi.canTouchEfiVariables = true;
      limine = {
        enable = true;
        maxGenerations = 3;
        # The default NixOS picture would hide the theme's background.
        style.wallpapers = [ ];
        # The keys are only enrolled when they are created, with the firmware in Setup Mode.
        secureBoot = {
          enable = true;
          autoGenerateKeys = true;
          autoEnrollKeys.enable = true;
        };
      };
    };
  };
}
