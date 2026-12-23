{
  den.aspects.claude-code.status-line.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.lib.stylix) colors;

      statusLine = pkgs.callPackage ./_status-line.nix {
        foreground =
          base: "38;2;${colors."${base}-rgb-r"};${colors."${base}-rgb-g"};${colors."${base}-rgb-b"}";
      };
    in
    {
      programs.claude-code.settings.statusLine = {
        type = "command";
        command = lib.getExe statusLine;
      };
    };
}
