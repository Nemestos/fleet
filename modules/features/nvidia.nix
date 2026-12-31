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
      # In bytes. The driver's own limit, about 1 GB, makes large games evict each other's shaders.
      environment.sessionVariables.__GL_SHADER_DISK_CACHE_SIZE = "12000000000";
      services.xserver.videoDrivers = [ "nvidia" ];
      hardware.nvidia = {
        branch = "latest";
        open = true;
      };
    };
  };
}
