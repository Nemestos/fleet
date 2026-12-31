{ den, lib, ... }:
let
  # NTFS does not record Unix owners: these are the first normal user and the `users` group.
  ownerUid = "1000";
  ownerGid = "100";

  steamPrefixes = "/var/lib/steam-compatdata";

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
  den.aspects.steam-game-disks = {
    nixos =
      { config, ... }:
      {
        options.programs.steam.gameDisks = lib.mkOption {
          type = lib.types.attrsOf lib.types.str;
          default = { };
          example = {
            "/mnt/games" = "0123456789ABCDEF";
          };
          description = "Mount points and UUIDs of the NTFS disks, shared with Windows, that hold a `SteamLibrary` folder.";
        };

        config = {
          fileSystems = lib.concatMapAttrs mountGameDisk config.programs.steam.gameDisks;
          systemd.tmpfiles.settings.steam-compatdata.${steamPrefixes}.d = {
            user = ownerUid;
            group = ownerGid;
            mode = "0755";
          };
        };
      };

    provides.to-users = {
      includes = [ den.aspects.steam-library-folders ];
      homeManager =
        { osConfig, ... }:
        {
          programs.steam.libraryFolders = map steamLibrary (lib.attrNames osConfig.programs.steam.gameDisks);
        };
    };
  };
}
