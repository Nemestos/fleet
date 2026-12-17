{
  flake.modules.darwin.zed =
    { config, lib, ... }:
    let
      home = config.home-manager.users.${config.system.primaryUser};
    in
    {
      system.defaults.dock.persistent-apps = lib.mkOrder 200 [
        "${home.home.homeDirectory}/${home.targets.darwin.copyApps.directory}/Zed.app"
      ];
    };

  flake.modules.homeManager.zed =
    { config, pkgs, ... }:
    let
      inherit (config.fleet) style;
      themes.gruvbox = {
        light = "Gruvbox Light";
        dark = "Gruvbox Dark";
      };
    in
    {
      # Not `extraPackages`: Zed.app is not wrapped, it reads the login shell's PATH.
      home.packages = with pkgs; [
        nixd
        nixfmt
      ];

      programs.zed-editor = {
        enable = true;
        extensions = [ "nix" ];
        userSettings = {
          disable_ai = true;
          telemetry = {
            diagnostics = false;
            metrics = false;
          };
          theme = themes.${style.theme} // {
            mode = "system";
          };
          buffer_font_family = style.font;
          terminal.font_family = style.font;
          base_keymap = "VSCode";
          ui_font_size = 15;
          buffer_font_size = 14;
          format_on_save = "on";
          inlay_hints.enabled = true;
          languages.Nix.language_servers = [
            "nixd"
            "!nil"
          ];
        };
      };
    };
}
