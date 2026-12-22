{ lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  den.schema.user.imports = [
    (
      { config, ... }:
      {
        options = {
          pseudo = mkOption {
            type = types.str;
            default = config.userName;
            description = "Public handle. The login name is `userName`.";
          };
          email = mkOption { type = types.str; };
          locale = mkOption {
            type = types.str;
            example = "en_US";
          };
          sshPublicKey = mkOption { type = types.str; };
          kdriveId = mkOption {
            type = types.str;
            description = "Number after `/drive/` in the address of the kDrive web app.";
          };
          uid = mkOption {
            type = types.nullOr types.int;
            default = null;
            description = "Set on Darwin so nix-darwin manages the existing account, login shell included.";
          };
        };
      }
    )
  ];
}
