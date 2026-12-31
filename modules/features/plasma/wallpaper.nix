{
  den.aspects.plasma.wallpaper.provides.to-users.homeManager =
    { pkgs, ... }:
    {
      programs.plasma.workspace.wallpaperSlideShow = {
        path = pkgs.callPackage ../_gruvbox-wallpapers.nix { } {
          category = "photography";
          wallpapers = [
            "canyon.jpg"
            "forest-3.jpg"
            "forest.jpg"
            "gruvbox-forest.jpg"
            "houseonthesideofalake.jpg"
            "mountains-2.png"
            "mountains2.jpg"
            "road-2.jpg"
            "sunforest.jpg"
          ];
          hash = "sha256-yXAlYgyR0GyM9SkS3CorsqCOMEsxRNqIo4OHrwtpCFo=";
        };
        interval = 900;
      };
    };
}
