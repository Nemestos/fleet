# JetBrains Mono patched with the Nerd Font glyphs (powerline separators, devicons), installed
# system-wide by nix-darwin (/Library/Fonts/Nix Fonts), and the face the terminal and the editor
# use: chosen here, with the font that provides it. Ghostty already embeds the Nerd Font symbols;
# Zed does not, and draws them only from a patched font.
let
  family = "JetBrainsMono Nerd Font";
in
{
  flake.modules.darwin.fonts =
    { pkgs, ... }:
    {
      fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
    };

  flake.modules.homeManager.fonts = {
    programs.ghostty.settings.font-family = family;
    programs.zed-editor.userSettings = {
      buffer_font_family = family;
      terminal.font_family = family;
    };
  };
}
