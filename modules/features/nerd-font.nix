{
  den.aspects.nerd-font.homeManager =
    { pkgs, ... }:
    {
      fonts.fontconfig.enable = true;
      home.packages = [ pkgs.nerd-fonts.hack ];
    };
}
