{
  den.aspects.zed.homeManager =
    {
      config,
      host,
      lib,
      pkgs,
      ...
    }:
    let
      hostOptions = ''(builtins.getFlake "${config.home.homeDirectory}/fleet").${host.class}Configurations.${host.name}.options'';
    in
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
          # Stylix would use its generic sans-serif font.
          ui_font_family = lib.mkForce ".ZedSans";

          languages.Nix = {
            language_servers = [
              "nixd"
              "!nil"
            ];
            format_on_save = "on";
            formatter.external.command = "nixfmt";
          };

          lsp.nixd.settings.options = {
            ${host.class}.expr = hostOptions;
            home-manager.expr = "${hostOptions}.home-manager.users.type.getSubOptions []";
          };
        };
      };
    };
}
