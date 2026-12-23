{
  den.aspects.kdrive.finder-favorite.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.programs.rclone.remotes.kdrive.mounts."") mountPoint;
      name = baseNameOf mountPoint;

      addFavorite = pkgs.writeShellApplication {
        name = "add-kdrive-finder-favorite";
        runtimeInputs = [ (pkgs.callPackage ./_mysides.nix { }) ];
        text = ''
          favorites=$(mysides list)
          if ! grep --quiet '^${name} -> ' <<< "$favorites"; then
            # Added while unmounted, the favorite would point to the empty folder underneath.
            /sbin/mount | grep --quiet --fixed-strings ' on ${mountPoint} ('
            mysides add ${name} 'file://${mountPoint}/'
          fi
        '';
      };
    in
    {
      launchd.agents.kdrive-finder-favorite = {
        enable = true;
        config = {
          ProgramArguments = [ (lib.getExe addFavorite) ];
          RunAtLoad = true;
          KeepAlive.SuccessfulExit = false;
        };
      };
    };
}
