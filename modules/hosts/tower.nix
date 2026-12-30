{ den, ... }:
{
  den.aspects.tower = {
    includes = [
      den.aspects.audio
      den.aspects.bluetooth
      den.aspects.cachyos-kernel
      den.aspects.flakes
      den.aspects.nvidia
      den.aspects.one-password
      den.aspects.plasma
      den.aspects.single-disk
      den.aspects.steam
      den.aspects.systemd-boot
      den.aspects.wifi
      den.aspects.workstation
    ];

    nixos = {
      # Placeholder until the installation: `ls -l /dev/disk/by-id` gives the real name.
      disko.devices.disk.main.device = "/dev/disk/by-id/REPLACE-WITH-THE-NIXOS-SSD";
      hardware = {
        cpu.amd.updateMicrocode = true;
        enableRedistributableFirmware = true;
      };
      system.stateVersion = "27.05";
      # Windows, on another disk, keeps the hardware clock in local time.
      time.hardwareClockInLocalTime = true;
    };
    provides.to-users.homeManager.home.stateVersion = "27.05";
  };
}
