{ den, lib, ... }:
{
  # Den's only behaviour from 2027-01-01: remove this line then.
  den.migrations.user-host-content.acknowledged = true;

  den.schema.user.classes = lib.mkDefault [ "homeManager" ];

  den.default.includes = [ den.batteries.define-user ];

  den.schema.host.includes = [
    den.batteries.hostname
    den.batteries.mutual-provider
    (
      { host, ... }:
      let
        managedUsers = lib.filter (user: user.uid != null) (lib.attrValues host.users);
      in
      {
        darwin.users = {
          knownUsers = map (user: user.userName) managedUsers;
          users = lib.listToAttrs (
            map (user: lib.nameValuePair user.userName { inherit (user) uid; }) managedUsers
          );
        };
      }
    )
    {
      os.home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
      };
    }
  ];
}
