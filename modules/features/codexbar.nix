# Menu bar: Claude usage limits (5-hour session, week) and cost, plus other coding providers. MIT.
# https://github.com/steipete/CodexBar
# Homebrew cask: nixpkgs lags several releases behind and its store copy cannot update itself. The cask
# also links the `codexbar` CLI. Providers are set in the app.
{
  flake.modules.darwin.codexbar.homebrew.casks = [ "codexbar" ];

  # Started at login by a declared agent: the app's own "Launch at login" toggle lives in its
  # preferences, outside the configuration. `open` is a no-op when it is already running.
  flake.modules.homeManager.codexbar.launchd.agents.codexbar = {
    enable = true;
    config = {
      ProgramArguments = [
        "/usr/bin/open"
        "-g"
        "-a"
        "/Applications/CodexBar.app"
      ];
      RunAtLoad = true;
    };
  };
}
