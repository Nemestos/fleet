# End-to-end, on the machine: after an activation, `fleet-verify` (run by fleet-switch) checks the
# result where evaluation cannot see it: apps installed, settings written, agents loaded. Each
# feature adds its own checks to `fleet.checks`; this feature runs them.
{ lib, ... }:
let
  # Each check is a shell application of its own: shellcheck at build time, strict mode at run
  # time. The runner goes on after a failure, so one run reports them all.
  verifier =
    pkgs: checks:
    pkgs.writeShellApplication {
      name = "fleet-verify";
      text = ''
        failed=0
      ''
      + lib.concatStrings (
        lib.mapAttrsToList (name: text: ''
          if output=$(${
            lib.getExe (
              pkgs.writeShellApplication {
                name = "check-${name}";
                inherit text;
              }
            )
          } 2>&1); then
            echo "✅ ${name}"
          else
            echo "❌ ${name}"
            if [ -n "$output" ]; then printf '%s\n' "$output" | sed 's/^/   /'; fi
            failed=1
          fi
        '') checks
      )
      + ''
        exit "$failed"
      '';
    };
in
{
  flake.modules.homeManager.verify =
    { config, pkgs, ... }:
    {
      options.fleet.checks = lib.mkOption {
        type = lib.types.attrsOf lib.types.lines;
        default = { };
        description = ''
          Shell checks `fleet-verify` runs on the machine after an activation, by name
          (`<feature>-<what>`). Each runs in strict mode and passes when it exits 0; what it prints
          is shown when it fails.
        '';
      };

      config.home.packages = [ (verifier pkgs config.fleet.checks) ];
    };

  perSystem =
    { pkgs, ... }:
    {
      # The runner itself: a failing check is reported with its output and fails the run.
      checks.fleet-verify =
        pkgs.runCommand "fleet-verify-test"
          {
            nativeBuildInputs = [
              (verifier pkgs {
                passes = "true";
                fails = ''
                  echo broken
                  exit 3
                '';
              })
            ];
          }
          ''
            if fleet-verify > report; then
              echo "fleet-verify succeeded although a check failed"
              exit 1
            fi
            cat report
            grep -qx '✅ passes' report
            grep -qx '❌ fails' report
            grep -qx '   broken' report
            touch $out
          '';
    };
}
