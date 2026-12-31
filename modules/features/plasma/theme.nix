{
  den.aspects.plasma.theme.provides.to-users.homeManager =
    { pkgs, ... }:
    {
      stylix.targets = {
        gtk.enable = true;
        kde.enable = true;
      };

      gtk.colorScheme = "dark";
      programs.plasma.workspace.iconTheme = "breeze-dark";

      # Steam's container hides the system's icons, but not the home directory.
      xdg.dataFile."icons/breeze_cursors".source =
        "${pkgs.kdePackages.breeze}/share/icons/breeze_cursors";
    };
}
