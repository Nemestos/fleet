{ lib, ... }:
let
  adoptAccounts =
    { host, ... }:
    let
      managedUsers = lib.filter (user: user.uid != null) (lib.attrValues host.users);
    in
    {
      name = "darwin-accounts/users";
      darwin.users = {
        knownUsers = map (user: user.userName) managedUsers;
        users = lib.listToAttrs (
          map (user: lib.nameValuePair user.userName { inherit (user) uid; }) managedUsers
        );
      };
    };
in
{
  den.aspects.darwin-accounts.includes = [ adoptAccounts ];
}
