{ lib, ... }:
let
  # `omp config set` validates each key and takes the value as text: JSON for lists, maps, booleans.
  configSetCommands =
    omp: settings:
    lib.mapAttrsToList (
      key: value:
      "${omp} config set ${
        lib.escapeShellArgs [
          key
          (if builtins.isString value then value else builtins.toJSON value)
        ]
      }"
    ) settings;

  settings = {
    "theme.dark" = "dark-gruvbox";
    "theme.light" = "light-gruvbox";
    symbolPreset = "nerd";
    # Nix provides the binary (`pkgs/omp-bin.nix`): updates come through nix-update, not omp.
    "startup.checkUpdate" = false;
    "github.enabled" = true;
  };
in
{
  flake.modules.homeManager.omp =
    { lib, pkgs, ... }:
    let
      omp = lib.getExe pkgs.omp-bin;
    in
    {
      fleet.codingAgent.command = lib.mkDefault "omp";

      home.packages = [ pkgs.omp-bin ];

      # Merged, not owned (omp rewrites config.yml): /settings keeps working, declared keys are
      # reset at each activation.
      home.activation.ompSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] (
        lib.concatMapStrings (command: "run ${command}\n") (configSetCommands omp settings)
      );

      # omp finds nixd only on PATH: an override of its built-in server, not a new one.
      home.file.".omp/agent/lsp.json".text = builtins.toJSON {
        nixd.command = lib.getExe pkgs.nixd;
      };

      fleet.checks.omp-runs = ''
        ${omp} --version >/dev/null
      '';

      fleet.checks.omp-settings = lib.concatLines (
        lib.mapAttrsToList (key: value: ''
          actual=$(${omp} config get ${key} --json | ${lib.getExe pkgs.jq} -c .value)
          if [ "$actual" != ${lib.escapeShellArg (builtins.toJSON value)} ]; then
            echo "omp ${key} is $actual"
            exit 1
          fi
        '') settings
      );
    };

  flake.tests.omp = {
    "test each setting becomes an omp config set, lists and booleans as JSON" = {
      expr = configSetCommands "/bin/omp" {
        "theme.dark" = "dark-gruvbox";
        "github.enabled" = true;
        disabledProviders = [ "ollama" ];
      };
      expected = [
        "/bin/omp config set disabledProviders '[\"ollama\"]'"
        "/bin/omp config set github.enabled true"
        "/bin/omp config set theme.dark dark-gruvbox"
      ];
    };
  };
}
