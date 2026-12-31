{ den, lib, ... }:
let
  # NTFS does not record Unix owners: these are the first normal user and the `users` group.
  ownerUid = "1000";
  ownerGid = "100";

  steamPrefixes = "/var/lib/steam-compatdata";

  gameDisks = {
    "/mnt/jeux-1" = "C8F4E7E5F4E7D42A";
    "/mnt/jeux-2" = "784CEDD44CED8D66";
  };

  steamLibrary = mountPoint: "${mountPoint}/SteamLibrary";

  mountGameDisk = mountPoint: uuid: {
    ${mountPoint} = {
      device = "/dev/disk/by-uuid/${uuid}";
      fsType = "ntfs";
      # Repairs are left to Windows: `fsck.ntfs` would run them on its own at boot.
      noCheck = true;
      options = [
        "uid=${ownerUid}"
        "gid=${ownerGid}"
        "umask=022"
        "noatime"
        "windows_names"
        "errors=remount-ro"
        "nofail"
        "x-systemd.device-timeout=10s"
      ];
    };
    # Proton prefixes contain names that Windows forbids, such as `c:`, so they stay on ext4.
    "${steamLibrary mountPoint}/steamapps/compatdata" = {
      device = steamPrefixes;
      fsType = "none";
      options = [
        "bind"
        "nofail"
      ];
    };
  };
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
      fileSystems = lib.concatMapAttrs mountGameDisk gameDisks;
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
      den.aspects.steam-library-folders
    ];
    provides.to-users.homeManager = {
      home.stateVersion = "27.05";

      programs.steam.libraryFolders = map steamLibrary (lib.attrNames gameDisks);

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
