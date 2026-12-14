# Menu bar: Claude usage limits (5-hour session, week) and cost, plus other coding providers. MIT.
# https://github.com/steipete/CodexBar
# Homebrew cask: nixpkgs lags several releases behind and its store copy cannot update itself. The cask
# also links the `codexbar` CLI. Providers, and launch at login, are set in the app.
{
  flake.modules.darwin.codexbar.homebrew.casks = [ "codexbar" ];
}
