{ den, ... }:
{
  den.aspects.macbook = {
    includes = [ den.aspects.determinate-nix ];

    darwin.system.stateVersion = 6;
    provides.to-users.homeManager.home.stateVersion = "26.11";
  };
}
