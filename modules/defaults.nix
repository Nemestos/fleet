{ den, lib, ... }:
{
  # Remove this line in the same change as the Den update that drops the migration, planned for
  # 2027-01-01. Without it, the current Den goes back to the old behaviour.
  den.migrations.user-host-content.acknowledged = true;

  den.schema.user.classes = lib.mkDefault [ "homeManager" ];

  den.default.includes = [ den.batteries.define-user ];

  den.schema.host.includes = [
    den.batteries.hostname
    den.batteries.mutual-provider
    den.aspects.darwin-accounts
    {
      os.home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
      };
    }
  ];
}
