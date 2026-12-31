let
  numLockOn = 0;
in
{
  # plasma-manager only configures the session. The login screen reads this file too.
  den.aspects.plasma.keyboard.nixos.environment.etc."xdg/kcminputrc".text = ''
    [Keyboard]
    NumLock=${toString numLockOn}
  '';
}
