{ den, ... }:
{
  den.aspects.vesktop = {
    includes = [
      (den.aspects.dock-app {
        name = "Vesktop";
        position = 4;
      })
    ];

    homeManager = {
      stylix.targets.vesktop.enable = true;

      programs.vesktop = {
        enable = true;
        vencord.mutableSettings = true;
      };
    };
  };
}
