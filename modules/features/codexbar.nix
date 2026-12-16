# Menu bar: Claude and OpenCode Go usage limits and cost. https://github.com/steipete/CodexBar
# A cask: nixpkgs lags behind, and a store copy cannot update itself.
let
  app = "/Applications/CodexBar.app";
in
{
  flake.modules.darwin.codexbar.homebrew.casks = [ "codexbar" ];

  flake.modules.homeManager.codexbar =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      assertions = [
        {
          assertion = config.programs.claude-code.enable;
          message = "codexbar: needs the claude-code feature (its Claude source).";
        }
      ];

      # Declared, unlike the app's own "Launch at login" toggle.
      launchd.agents.codexbar = {
        enable = true;
        # Listed as "sh" (wait4path wrapper): macOS ignores AssociatedBundleIdentifiers on Apple's /bin/sh.
        config = {
          ProgramArguments = [
            "/usr/bin/open"
            "-g"
            "-a"
            app
          ];
          RunAtLoad = true;
        };
      };

      # The CLI source (`/usage`): OAuth's Keychain access breaks at Claude Code's next token write.
      home.activation.codexbarClaudeSource = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ -x ${app}/Contents/Helpers/CodexBarCLI ]; then
          run ${app}/Contents/Helpers/CodexBarCLI config set-source --provider claude --source cli >/dev/null
          # Auto source: the API key if one is set, else the opencode.ai session cookie.
          run ${app}/Contents/Helpers/CodexBarCLI config enable --provider opencodego >/dev/null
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
        codexbar-opencodego-enabled = ''
          ${app}/Contents/Helpers/CodexBarCLI config dump --format json \
            | ${lib.getExe pkgs.jq} -e '.providers[] | select(.id == "opencodego") | .enabled' >/dev/null
        '';
      };
    };
}
