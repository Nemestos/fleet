{
  flake.modules.darwin.security = {
    networking.applicationFirewall = {
      enable = true;
      enableStealthMode = true;
    };

    system.defaults.loginwindow.GuestEnabled = false;

    security.pam.services.sudo_local = {
      touchIdAuth = true;
      reattach = true;
    };

    # Negative timeouts last until reboot; sudo's default tty tickets keep terminal sessions separate.
    security.sudo.extraConfig = "Defaults timestamp_timeout=-1";
  };

  flake.modules.homeManager.security.fleet.checks.security-sudo-cache = ''
    /usr/bin/grep -Fqx 'Defaults timestamp_timeout=-1' \
      /etc/sudoers.d/10-nix-darwin-extra-config
  '';
}
