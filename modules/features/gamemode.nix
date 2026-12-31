{
  den.aspects.gamemode = {
    nixos.programs.gamemode.enable = true;

    # GameMode's polkit rule only lets this group change the CPU governor.
    provides.to-users.user.extraGroups = [ "gamemode" ];
  };
}
