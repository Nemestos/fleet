# Homebrew for what nixpkgs does not package well on macOS. Features and hosts add their casks
# to `homebrew.casks` (and set `homebrew.enable`). Anything not declared is uninstalled on
# activation; `zap` is avoided because it would also delete the apps' data.
{
  flake.modules.darwin.homebrew.homebrew = {
    enable = true;
    onActivation.cleanup = "uninstall";
    # Puts Homebrew on PATH in fish and zsh (the installer only edits ~/.zprofile).
    enableFishIntegration = true;
    enableZshIntegration = true;
  };
}
