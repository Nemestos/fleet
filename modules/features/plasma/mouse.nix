let
  # LIBINPUT_CONFIG_ACCEL_PROFILE_FLAT
  flatProfile = 1;
in
{
  den.aspects.plasma.mouse.provides.to-users.homeManager = {
    # plasma-manager's `input.mice` needs the USB identifiers of each mouse.
    programs.plasma.configFile.kcminputrc."Libinput/Defaults/Pointer".PointerAccelerationProfile =
      flatProfile;
  };
}
