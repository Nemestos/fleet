# Typed data carried by every user. Values live in `den.users.<name>`,
# aspects read them through their `user` argument.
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
        };
      }
    )
  ];
}
