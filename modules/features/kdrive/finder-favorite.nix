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

      # nixpkgs repackages the upstream x86_64 binary, which needs Rosetta.
      mysides = pkgs.mysides.overrideAttrs {
        version = "1.0.1-unstable-2024-02-16";
        src = pkgs.fetchFromGitHub {
          owner = "mosen";
          repo = "mysides";
          rev = "355d010b61c4ad36fcdd84b0f9e6ec530369bd1b";
          hash = "sha256-aAZOGeU8lvMPxBIHKbNNe5WVHvSfRpjgnqJ6qV4Jw00=";
        };
        nativeBuildInputs = [ ];
        unpackPhase = null;
        dontBuild = false;
        buildPhase = ''
          runHook preBuild
          $CC -fobjc-arc -framework Foundation -framework CoreServices src/main.m -o mysides
          runHook postBuild
        '';
        installPhase = ''
          runHook preInstall
          install -Dm755 mysides -t $out/bin
          runHook postInstall
        '';
      };

      addFavorite = pkgs.writeShellApplication {
        name = "add-kdrive-finder-favorite";
        runtimeInputs = [ mysides ];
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
