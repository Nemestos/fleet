let
  minutes = 60;
in
{
  den.aspects.plasma.power.provides.to-users.homeManager.programs.plasma = {
    kscreenlocker.timeout = 20;
    powerdevil.AC = {
      dimDisplay.idleTimeout = 15 * minutes;
      turnOffDisplay.idleTimeout = 20 * minutes;
      autoSuspend = {
        action = "sleep";
        idleTimeout = 60 * minutes;
      };
    };
  };
}
