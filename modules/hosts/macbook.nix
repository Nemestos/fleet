{ den, ... }:
{
  den.aspects.macbook = {
    includes = [
      den.aspects.determinate-nix
      den.aspects.touch-id
    ];

    darwin.system.stateVersion = 6;
    provides.to-users.homeManager.home.stateVersion = "26.11";
  };
}
