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
          language = mkOption {
            type = types.str;
            default = lib.head (lib.splitString "_" config.locale);
            defaultText = lib.literalMD "the language part of `locale`";
          };
          timeZone = mkOption {
            type = types.str;
            example = "Europe/Paris";
          };
          keyboardLayout = mkOption {
            type = types.str;
            example = "fr";
            description = "XKB layout name.";
          };
          sshPublicKey = mkOption { type = types.str; };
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
