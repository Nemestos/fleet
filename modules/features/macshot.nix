# Screenshots: capture, annotate, OCR, scroll capture, recording. Native, GPL-3.0.
# https://github.com/sw33tLie/macshot
# Homebrew cask: nixpkgs lags several releases behind, and Screen Recording permission is tied to
# a stable /Applications path signed by the developer. Hotkeys (default ⌘⇧X) are set in the app.
{
  flake.modules.darwin.macshot.homebrew.casks = [ "macshot" ];
}
