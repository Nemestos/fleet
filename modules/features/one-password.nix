{ den, lib, ... }:
{
  den.aspects.one-password = {
    includes = [ (den.batteries.unfree [ "1password" ]) ];

    os.programs._1password-gui.enable = true;

    nixos =
      { host, ... }:
      {
        programs._1password-gui.polkitPolicyOwners = map (user: user.userName) (lib.attrValues host.users);
      };
  };
}
