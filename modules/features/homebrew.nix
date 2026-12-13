{
  flake.modules.darwin.homebrew.homebrew = {
    enable = true;
    # Undeclared casks are removed; `zap` would also delete their data.
    onActivation.cleanup = "uninstall";
    enableFishIntegration = true;
    enableZshIntegration = true;
  };
}
