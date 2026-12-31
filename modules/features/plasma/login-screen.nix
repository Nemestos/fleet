{
  den.aspects.plasma.login-screen.nixos =
    { config, lib, ... }:
    let
      # The login screen is shared: it takes the look of the first user.
      user = lib.head (lib.attrValues config.home-manager.users);
      # Stylix names the file after the letters of the scheme's name.
      colorScheme = lib.concatStrings (
        lib.filter lib.isString (builtins.split "[^a-zA-Z]" user.lib.stylix.colors.scheme)
      );
    in
    {
      # The greeter reads its colours from its own user's kdeglobals.
      systemd.tmpfiles.settings."10-login-screen-colors"."/var/lib/plasmalogin/.config/kdeglobals"."L+".argument =
        "${user.home.path}/share/color-schemes/${colorScheme}.colors";

      # The module's `settings` escapes the brackets of nested groups.
      environment.etc."plasmalogin.conf.d/50-wallpaper.conf".text = ''
        [Greeter][Wallpaper][org.kde.image][General]
        Image=file://${user.programs.plasma.workspace.wallpaperSlideShow.path}/gruvbox-forest.jpg
      '';
    };
}
