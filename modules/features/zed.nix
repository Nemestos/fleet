{
  den.aspects.zed.homeManager =
    { pkgs, ... }:
    {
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
}
