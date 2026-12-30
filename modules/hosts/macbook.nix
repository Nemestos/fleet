{ den, ... }:
{
  den.aspects.macbook = {
    includes = [
      den.aspects.determinate-nix
      den.aspects.macos._
      den.aspects.one-password
      den.aspects.touch-id
      den.aspects.workstation
    ];

    darwin.system.stateVersion = 6;
    provides.to-users.homeManager.home.stateVersion = "26.11";
  };
}
