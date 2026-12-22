{ den, ... }:
{
  den.aspects.one-password = {
    includes = [ (den.batteries.unfree [ "1password" ]) ];

    os.programs._1password-gui.enable = true;
  };
}
