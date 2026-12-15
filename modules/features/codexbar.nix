# Menu bar: Claude usage limits and cost. https://github.com/steipete/CodexBar
# A cask: nixpkgs lags behind, and a store copy cannot update itself.
let
  app = "/Applications/CodexBar.app";
in
{
  flake.modules.darwin.codexbar.homebrew.casks = [ "codexbar" ];

  flake.modules.homeManager.codexbar =
    { lib, pkgs, ... }:
    {
      # Declared, unlike the app's own "Launch at login" toggle.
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

      # The CLI source (`/usage`): OAuth's Keychain access breaks at Claude Code's next token write.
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
