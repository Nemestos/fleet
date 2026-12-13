# Zed from nixpkgs, configured by home-manager. Settings stay editable from Zed's UI;
# the values below are merged in on each activation.
{ config, ... }:
{
  flake.modules.darwin.zed.home-manager.sharedModules = [ config.flake.modules.homeManager.zed ];

  flake.modules.homeManager.zed =
    { pkgs, ... }:
    {
      # Nix language server and formatter, on the PATH: Zed reads it from the login shell (fish),
      # even when opened from the Dock. nixd formats with nixfmt by default.
      home.packages = with pkgs; [
        nixd
        nixfmt
      ];

      programs.zed-editor = {
        enable = true;
        extensions = [ "nix" ];
        userSettings = {
          # No AI features at all (agent, edit predictions, inline assistant), no telemetry.
          disable_ai = true;
          telemetry = {
            diagnostics = false;
            metrics = false;
          };
          # Built-in Gruvbox, following the macOS appearance.
          theme = {
            mode = "system";
            light = "Gruvbox Light";
            dark = "Gruvbox Dark";
          };
          base_keymap = "VSCode";
          ui_font_size = 15;
          buffer_font_size = 14;
          format_on_save = "on";
          inlay_hints.enabled = true; # types and parameter names inline, from the language server
          # nixd only (the Nix extension also starts nil by default).
          languages.Nix.language_servers = [
            "nixd"
            "!nil"
          ];
        };
      };
    };
}
