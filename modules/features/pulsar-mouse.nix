_:
let
  dongle = "3710:5501";
in
{
  # After a short freeze of the computer, the 8K dongle can send packets that are too large (-75).
  # The kernel retries forever, and the mouse stays dead until the dongle is reset.
  den.aspects.pulsar-mouse.nixos =
    { config, pkgs, ... }:
    {
      systemd.services.pulsar-mouse-reset = {
        description = "Reset the Pulsar mouse dongle when it stops working";
        wantedBy = [ "multi-user.target" ];
        path = [
          config.systemd.package
          pkgs.usbutils
        ];
        script = ''
          read -r _ < <(journalctl --dmesg --follow --lines=0 --grep='input irq status -75 received')
          usbreset ${dongle}
        '';
        serviceConfig = {
          Restart = "always";
          RestartSec = 1;
        };
      };
    };
}
