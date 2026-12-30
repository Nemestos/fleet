{ den, ... }:
{
  den.aspects.nvidia = {
    includes = [
      (den.batteries.unfree [
        "nvidia-settings"
        "nvidia-x11"
      ])
    ];

    nixos = {
      services.xserver.videoDrivers = [ "nvidia" ];
      hardware.nvidia = {
        branch = "latest";
        open = true;
      };
    };
  };
}
