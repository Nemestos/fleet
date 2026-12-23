{ den, ... }:
{
  den.aspects.zed = {
    includes = [
      (den.aspects.dock-app {
        name = "Zed";
        position = 3;
      })
    ];

    homeManager =
      { pkgs, ... }:
      {
        stylix.targets.zed.enable = true;

        programs.zed-editor = {
          enable = true;
          extensions = [ "nix" ];
          extraPackages = [
            pkgs.nixd
            pkgs.nixfmt
          ];

          userSettings = {
            disable_ai = true;
            telemetry = {
              diagnostics = false;
              metrics = false;
            };
            auto_update = false;

            languages.Nix = {
              language_servers = [
                "nixd"
                "!nil"
              ];
              format_on_save = "on";
              formatter.external.command = "nixfmt";
            };
          };
        };
      };
  };
}
