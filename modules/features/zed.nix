# Zed from nixpkgs, configured by home-manager. Settings stay editable from Zed's UI;
# the values below are merged in on each activation.
{ config, ... }:
{
  flake.modules.darwin.zed.home-manager.sharedModules = [ config.flake.modules.homeManager.zed ];

  flake.modules.homeManager.zed =
    { lib, pkgs, ... }:
    {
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
          # Store paths, not PATH lookups: Zed.app opened from the Dock is not wrapped.
          lsp.nixd.binary.path = lib.getExe pkgs.nixd;
          languages.Nix = {
            language_servers = [
              "nixd"
              "!nil"
            ];
            formatter.external.command = lib.getExe pkgs.nixfmt;
          };
        };
      };
    };
}
