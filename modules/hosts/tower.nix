{ den, ... }:
let
  # NTFS does not record Unix owners: these are the first normal user and the `users` group.
  ownerUid = "1000";
  ownerGid = "100";

  ntfsOptions = [
    "uid=${ownerUid}"
    "gid=${ownerGid}"
    "umask=022"
    "noatime"
    "windows_names"
    "errors=remount-ro"
    "nofail"
    "x-systemd.device-timeout=10s"
  ];

  steamPrefixes = "/var/lib/steam-compatdata";
in
{
  den.aspects.tower = {
    includes = [
      den.aspects.audio
      den.aspects.bluetooth
      den.aspects.cachyos-kernel
      den.aspects.flakes
      den.aspects.gamemode
      den.aspects.intel-wifi
      den.aspects.limine
      den.aspects.ntsync
      den.aspects.nvidia
      den.aspects.one-password
      den.aspects.plasma._
      den.aspects.pulsar-mouse
      den.aspects.single-disk
      den.aspects.ssh-server
      den.aspects.steam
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
      fileSystems = {
        "/mnt/jeux-1" = {
          device = "/dev/disk/by-uuid/C8F4E7E5F4E7D42A";
          fsType = "ntfs";
          # Repairs are left to Windows: `fsck.ntfs` would run them on its own at boot.
          noCheck = true;
          options = ntfsOptions;
        };
        # Proton prefixes contain names that Windows forbids, such as `c:`, so they stay on ext4.
        "/mnt/jeux-1/SteamLibrary/steamapps/compatdata" = {
          device = steamPrefixes;
          fsType = "none";
          options = [
            "bind"
            "nofail"
          ];
        };
        # Read-only until `chkdsk /f` in Windows repairs the index of SteamLibrary/steamapps/depotcache.
        "/mnt/jeux-2" = {
          device = "/dev/disk/by-uuid/784CEDD44CED8D66";
          fsType = "ntfs";
          noCheck = true;
          options = ntfsOptions ++ [ "ro" ];
        };
      };
      hardware = {
        cpu.amd.updateMicrocode = true;
        enableRedistributableFirmware = true;
      };
      # With every band, the card sometimes joins 6 GHz, slower than 5 GHz where the machine stands, and
      # changes band during downloads, which stalls the connection.
      networking.networkmanager.ensureProfiles.profiles.home.wifi.band = "a";
      system.stateVersion = "27.05";
      systemd.tmpfiles.settings.steam-compatdata.${steamPrefixes}.d = {
        user = ownerUid;
        group = ownerGid;
        mode = "0755";
      };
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
