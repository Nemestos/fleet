{ den, lib, ... }:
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
        vencord = {
          mutableSettings = true;
          themes.stylix = lib.mkAfter (builtins.readFile ./_vesktop-tokens.css);
        };
      };
    };
  };
}
