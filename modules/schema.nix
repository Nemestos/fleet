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
          firstName = mkOption {
            type = types.nullOr types.str;
            default = null;
          };
          lastName = mkOption {
            type = types.nullOr types.str;
            default = null;
          };
          pseudo = mkOption {
            type = types.str;
            default = config.userName;
            description = "Public handle. The login name is `userName`.";
          };
          email = mkOption { type = types.str; };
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
