{ inputs, lib, ... }:
let
  # Activation runs `brew bundle`, whose failure for one cask does not stop the others.
  casksInstalled = brew: casks: ''
    installed=$(${brew} list --cask)
    casks=(${lib.escapeShellArgs casks}) # a literal list of one fails shellcheck (SC2043)
    missing=0
    for cask in "''${casks[@]}"; do
      if ! grep -qx "$cask" <<< "$installed"; then
        echo "not installed: $cask"
        missing=1
      fi
    done
    exit "$missing"
  '';
in
{
  flake.modules.darwin.homebrew =
    { config, ... }:
    {
      imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

      # Homebrew itself, pinned by flake.lock; takes over an existing install, keeping its packages.
      nix-homebrew = {
        enable = true;
        user = config.system.primaryUser;
        autoMigrate = true;
      };

      homebrew = {
        enable = true;
        # Undeclared casks are removed; `zap` would also delete their data.
        onActivation.cleanup = "uninstall";
        enableFishIntegration = true;
        # Casks' commands on zsh's PATH too: Claude Code's Bash tool runs zsh, not fish.
        enableZshIntegration = true;
      };
    };

  flake.modules.homeManager.homebrew =
    { osConfig, ... }:
    {
      fleet.checks.homebrew-casks-installed = casksInstalled "${osConfig.homebrew.prefix}/bin/brew" (
        map (cask: cask.name) osConfig.homebrew.casks
      );
    };

  perSystem =
    { pkgs, ... }:
    {
      checks.homebrew-casks-installed-selftest =
        let
          check =
            casks:
            lib.getExe (
              pkgs.writeShellApplication {
                name = "check";
                text = ''
                  brew() { printf '%s\n' firefox claude-code; }
                ''
                + casksInstalled "brew" casks;
              }
            );
        in
        pkgs.runCommand "homebrew-casks-installed-selftest" { } ''
          ${check [ "firefox" ]}
          if ${
            check [
              "firefox"
              "claude"
            ]
          } > report; then
            echo "passed although claude is not installed, only claude-code"
            exit 1
          fi
          grep -qx 'not installed: claude' report
          touch $out
        '';
    };
}
