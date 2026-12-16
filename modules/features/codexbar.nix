# Menu bar: Claude and OpenCode Go usage limits and cost. https://github.com/steipete/CodexBar
# A cask: nixpkgs lags behind, and a store copy cannot update itself.
{ config, ... }:
let
  inherit (config.flake.meta) owner;
  app = "/Applications/CodexBar.app";
  cli = "${app}/Contents/Helpers/CodexBarCLI";
in
{
  flake.modules.darwin.codexbar =
    { config, lib, ... }:
    {
      homebrew.casks = [ "codexbar" ];

      sops.secrets.opencode-api-key.owner = owner.username;
      # After sops-nix's own postActivation (mkAfter): home-manager's would read the previous key.
      system.activationScripts.postActivation.text = lib.mkOrder 1600 ''
        if [ -x ${cli} ]; then
          # shellcheck disable=SC2024 # root reads the secret; the user's CLI gets it on stdin.
          /usr/bin/sudo --set-home -u ${owner.username} ${cli} config set-api-key --provider opencodego \
            --stdin < ${config.sops.secrets.opencode-api-key.path} >/dev/null
        fi
      '';
    };

  flake.modules.homeManager.codexbar =
    {
      config,
      lib,
      osConfig,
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
        if [ -x ${cli} ]; then
          run ${cli} config set-source --provider claude --source cli >/dev/null
        fi
      '';

      fleet.checks = {
        codexbar-agent-loaded = ''
          /bin/launchctl print "gui/$(id -u)/org.nix-community.home.codexbar" > /dev/null
        '';
        codexbar-claude-source = ''
          source=$(${cli} config dump --format json \
            | ${lib.getExe pkgs.jq} -r '.providers[] | select(.id == "claude") | .source')
          if [ "$source" != cli ]; then
            echo "Claude source is $source"
            exit 1
          fi
        '';
        codexbar-opencodego-enabled = ''
          ${cli} config dump --format json \
            | ${lib.getExe pkgs.jq} -e '.providers[] | select(.id == "opencodego") | .enabled' >/dev/null
        '';
        codexbar-opencodego-key = ''
          stored=$(${cli} config dump --show-secrets --format json \
            | ${lib.getExe pkgs.jq} -r '.providers[] | select(.id == "opencodego") | .apiKey')
          if [ "$stored" != "$(cat ${osConfig.sops.secrets.opencode-api-key.path})" ]; then
            echo "CodexBar's OpenCode Go key is not the one in secrets/secrets.yaml"
            exit 1
          fi
        '';
      };
    };
}
