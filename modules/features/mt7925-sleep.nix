{ lib, ... }:
{
  # The MT7925 Wi-Fi driver times out on resume (pci_pm_resume returns -110), which keeps the screen
  # black for 4 more seconds. Remove once the driver resumes by itself.
  den.aspects.mt7925-sleep.nixos =
    { pkgs, ... }:
    let
      modprobe = lib.getExe' pkgs.kmod "modprobe";
    in
    {
      powerManagement = {
        powerDownCommands = "${modprobe} -r mt7925e";
        resumeCommands = "${modprobe} mt7925e";
      };
    };
}
