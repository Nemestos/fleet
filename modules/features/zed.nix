{
  flake.modules.homeManager.zed =
    { pkgs, ... }:
    {
      # On the PATH rather than in `extraPackages`: Zed.app is not wrapped, it reads the login
      # shell's PATH. nixd formats with nixfmt.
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
          theme = {
            mode = "system";
            light = "Gruvbox Light";
            dark = "Gruvbox Dark";
          };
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
