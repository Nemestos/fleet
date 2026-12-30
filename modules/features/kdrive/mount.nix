{ den, lib, ... }:
{
  den.schema.user.imports = [
    {
      options.kdriveId = lib.mkOption {
        type = lib.types.str;
        description = "Number after `/drive/` in the address of the kDrive web app.";
      };
    }
  ];

  den.aspects.kdrive.mount = {
    includes = [ den.aspects.secrets ];

    homeManager =
      {
        config,
        pkgs,
        user,
        ...
      }:
      let
        inherit (pkgs.stdenv.hostPlatform) isDarwin;
        oauthToken = "kdrive-oauth-token.json";
      in
      {
        sops = {
          secrets.kdrive-api-token = { };
          # rclone only takes an OAuth token. An API token has no expiry, so rclone
          # never has to write a refreshed one to the generated rclone.conf.
          templates.${oauthToken}.content = builtins.toJSON {
            access_token = config.sops.placeholder.kdrive-api-token;
          };
        };

        programs.rclone = {
          enable = true;
          remotes.kdrive = {
            config = {
              type = "kdrive";
              drive_id = user.kdriveId;
            };
            secrets.token = config.sops.templates.${oauthToken}.path;
            mounts."" = {
              enable = true;
              mountPoint = "${config.home.homeDirectory}/kDrive";
              # A FUSE mount would need the macFUSE kernel extension.
              mountType = lib.mkIf isDarwin "nfsmount";
              # Otherwise Finder files the folder under a "localhost" server.
              options = lib.mkIf isDarwin { option = "nobrowse"; };
            };
          };
        };
      };
  };
}
