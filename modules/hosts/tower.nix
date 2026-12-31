{ den, ... }:
{
  den.aspects.tower = {
    includes = [
      den.aspects.audio
      den.aspects.bluetooth
      den.aspects.cachyos-kernel
      den.aspects.flakes
      den.aspects.gamemode
      den.aspects.headphone-equalizer
      den.aspects.intel-wifi
      den.aspects.limine
      den.aspects.motherboard-sensors
      den.aspects.ntsync
      den.aspects.nvidia
      den.aspects.one-password
      den.aspects.plasma._
      den.aspects.pulsar-mouse
      den.aspects.single-disk
      den.aspects.ssh-server
      den.aspects.steam
      den.aspects.steam-game-disks
      den.aspects.transparent-hugepages
      den.aspects.wifi
      den.aspects.workstation
      den.aspects.zram
    ];

    nixos = {
      # Limine compares the case of the path. The identifier is the PARTUUID of Windows' EFI partition.
      boot.loader.limine.extraEntries = ''
        /Windows
          protocol: efi
          path: guid(28c2b27d-e4fe-4b54-ade6-26b83675cd1c):/EFI/Microsoft/Boot/bootmgfw.efi
      '';
      disko.devices.disk.main.device = "/dev/disk/by-id/ata-Samsung_SSD_860_EVO_500GB_S4XBNF1N104058E";
      hardware = {
        cpu.amd.updateMicrocode = true;
        enableRedistributableFirmware = true;
      };
      # With every band, the card sometimes joins 6 GHz, slower than 5 GHz where the machine stands, and
      # changes band during downloads, which stalls the connection.
      networking.networkmanager.ensureProfiles.profiles.home.wifi.band = "a";
      programs.steam = {
        config.apps."2357570" = {
          name = "Overwatch";
          wrappers = [ "gamemoderun" ];
        };
        gameDisks = {
          "/mnt/jeux-1" = "C8F4E7E5F4E7D42A";
          "/mnt/jeux-2" = "784CEDD44CED8D66";
        };
      };
      system.stateVersion = "27.05";
      # Windows, on another disk, keeps the hardware clock in local time.
      time.hardwareClockInLocalTime = true;
    };
    provides.to-users.includes = [
      den.aspects.firefox-hdr
      den.aspects.hdr-toggle
      den.aspects.mpv
    ];
    provides.to-users.homeManager = {
      home.stateVersion = "27.05";

      programs.plasma.startup.startupScript.display = {
        runAlways = true;
        # The reference white of HDR content; KWin would pick the monitor's 265 nits.
        text = ''
          kscreen-doctor \
            output.DP-3.mode.3840x2160@240 \
            output.DP-3.scale.1.5 \
            output.DP-3.hdr.disable \
            output.DP-3.wcg.disable \
            output.DP-3.sdr-brightness.203 \
            output.DP-3.vrrpolicy.never
        '';
      };
    };
  };
}
