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
        # Zed downloads extensions itself, so their versions are not pinned.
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
          # Nix updates it: the app cannot replace itself in the store.
          auto_update = false;
          # Zed's own interface font, instead of the generic one from the theme.
          ui_font_family = lib.mkForce ".ZedSans";

          languages.Nix = {
            language_servers = [
              "nixd"
              "!nil"
            ];
            format_on_save = "on";
            formatter.external.command = "nixfmt";
          };

          # Completion for the options of this host.
          lsp.nixd.settings.options = {
            ${host.class}.expr = hostOptions;
            home-manager.expr = "${hostOptions}.home-manager.users.type.getSubOptions []";
          };
        };
      };
    };
}
