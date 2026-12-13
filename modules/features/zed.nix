# Zed from nixpkgs, configured by home-manager. Settings stay editable from Zed's UI;
# the values below are merged in on each activation.
{ config, ... }:
{
  flake.modules.darwin.zed.home-manager.sharedModules = [ config.flake.modules.homeManager.zed ];

  flake.modules.homeManager.zed =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.zed-editor = {
        enable = true;
        extensions = [ "nix" ];
        userSettings = {
          telemetry = {
            diagnostics = false;
            metrics = false;
          };
          base_keymap = "VSCode";
          ui_font_size = 15;
          buffer_font_size = 14;
          format_on_save = "on";
          terminal = lib.mkIf config.programs.fish.enable {
            shell.program = lib.getExe config.programs.fish.package;
          };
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
