let
  # ElectricNone in KWin's ElectricBorder enumeration
  noBorder = 9;
in
{
  den.aspects.plasma.hot-corners.provides.to-users.homeManager = {
    programs.plasma.configFile.kwinrc.Effect-overview.BorderActivate = noBorder;
  };
}
