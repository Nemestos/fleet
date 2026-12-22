{ den, lib, ... }:
{
  # Den's only behaviour from 2027-01-01: remove this line then.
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
