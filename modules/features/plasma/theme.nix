{
  den.aspects.plasma.theme.provides.to-users.homeManager =
    { pkgs, ... }:
    {
      stylix.targets = {
        gtk.enable = true;
        kde.enable = true;
      };

      # Steam's container hides the system's icons, but not the home directory.
      xdg.dataFile."icons/breeze_cursors".source =
        "${pkgs.kdePackages.breeze}/share/icons/breeze_cursors";
    };
}
