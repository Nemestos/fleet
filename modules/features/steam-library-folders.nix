{ lib, ... }:
{
  den.aspects.steam-library-folders.homeManager =
    { config, pkgs, ... }:
    let
      addLibraryFolders = pkgs.writers.writePython3Bin "add-steam-library-folders" {
        libraries = [ pkgs.python3Packages.vdf ];
        flakeIgnore = [ "E501" ]; # line length
      } (builtins.readFile ./steam-library-folders.py);
    in
    {
      options.programs.steam.libraryFolders = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "Existing Steam libraries to list in Steam. Folders added in Steam itself are kept.";
      };

      config.systemd.user.services.steam-library-folders = {
        Unit.Description = "List the declared Steam library folders in Steam";
        Install.WantedBy = [ "default.target" ];
        Service = {
          Type = "oneshot";
          # Steam rewrites its list when it exits.
          ExecCondition = "${lib.getExe pkgs.bash} -c '! ${lib.getExe' pkgs.procps "pgrep"} -u %U -x steam'";
          ExecStart = "${lib.getExe addLibraryFolders} ${lib.escapeShellArgs config.programs.steam.libraryFolders}";
        };
      };
    };
}
