# Menu bar: Claude usage limits (5-hour session, week) and cost, plus other coding providers. MIT.
# https://github.com/steipete/CodexBar
# Homebrew cask: nixpkgs lags several releases behind and its store copy cannot update itself. The cask
# also links the `codexbar` CLI. Other providers are set in the app.
let
  # The cask's app; its CLI is inside, wherever Homebrew lives.
  app = "/Applications/CodexBar.app";
in
{
  flake.modules.darwin.codexbar.homebrew.casks = [ "codexbar" ];

  flake.modules.homeManager.codexbar =
    { lib, pkgs, ... }:
    {
      # Started at login by a declared agent: the app's own "Launch at login" toggle lives in its
      # preferences, outside the configuration. `open` is a no-op when it is already running.
      launchd.agents.codexbar = {
        enable = true;
        config = {
          ProgramArguments = [
            "/usr/bin/open"
            "-g"
            "-a"
            app
          ];
          RunAtLoad = true;
          # Shown as CodexBar in Login Items, not as "sh" (the wait4path wrapper).
          AssociatedBundleIdentifiers = [ "com.steipete.codexbar" ];
        };
      };

      # Claude limits through Claude Code's own `/usage` (the CLI source). The default (Auto)
      # starts with OAuth, which reads Claude Code's Keychain item: by default only after a manual
      # Refresh, and Claude Code's next token write can revoke the access granted. The app's
      # config.json also holds state it writes, so the setting is applied rather than the file owned.
      home.activation.codexbarClaudeSource = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ -x ${app}/Contents/Helpers/CodexBarCLI ]; then
          run ${app}/Contents/Helpers/CodexBarCLI config set-source --provider claude --source cli >/dev/null
        fi
      '';

      fleet.checks = {
        codexbar-agent-loaded = ''
          /bin/launchctl print "gui/$(id -u)/org.nix-community.home.codexbar" > /dev/null
        '';
        codexbar-claude-source = ''
          source=$(${app}/Contents/Helpers/CodexBarCLI config dump --format json \
            | ${lib.getExe pkgs.jq} -r '.providers[] | select(.id == "claude") | .source')
          if [ "$source" != cli ]; then
            echo "Claude source is $source"
            exit 1
          fi
        '';
      };
    };
}
