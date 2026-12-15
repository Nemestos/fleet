{ lib, ... }:
{
  flake.modules.homeManager.omp =
    { pkgs, ... }:
    {
      fleet.codingAgent.command = lib.mkDefault "omp";

      home.packages = [ pkgs.omp-bin ];

      # omp finds nixd only on PATH: an override of its built-in server, not a new one.
      home.file.".omp/agent/lsp.json".text = builtins.toJSON {
        nixd.command = lib.getExe pkgs.nixd;
      };

      fleet.checks.omp-runs = ''
        ${lib.getExe pkgs.omp-bin} --version >/dev/null
      '';
    };
}
