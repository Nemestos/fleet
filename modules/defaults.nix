# Applied to the whole fleet.
{ den, lib, ... }:
{
  # A user aspect only changes its host through an explicit `provides`.
  # This becomes Den's only behaviour on 2027-01-01.
  den.migrations.user-host-content.acknowledged = true;

  den.schema.user.classes = lib.mkDefault [ "homeManager" ];

  den.default.includes = [ den.batteries.define-user ];

  den.schema.host.includes = [
    den.batteries.hostname
    den.batteries.mutual-provider
    {
      os.home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
      };
    }
  ];
}
