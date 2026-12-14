# JetBrains Mono, Ghostty's default face, patched with the Nerd Font glyphs (powerline
# separators, devicons) that status lines and prompts draw. Installed system-wide by nix-darwin
# (/Library/Fonts/Nix Fonts), so every app can pick it: family "JetBrainsMono Nerd Font".
{
  flake.modules.darwin.fonts =
    { pkgs, ... }:
    {
      fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
    };
}
