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

  flake.modules.homeManager.security.fleet.checks = {
    security-firewall = ''
      global=$(/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate)
      stealth=$(/usr/libexec/ApplicationFirewall/socketfilterfw --getstealthmode)
      # State 1: on, without blocking all incoming connections (2).
      if [[ $global != *"(State = 1)"* || $stealth != *"stealth mode is on"* ]]; then
        printf '%s\n' "$global" "$stealth"
        exit 1
      fi
    '';
    security-sudo-touch-id = ''
      pam=/etc/pam.d/sudo_local
      if ! /usr/bin/grep -Eq '^auth[[:space:]]+sufficient[[:space:]]+pam_tid\.so$' $pam; then
        /bin/cat $pam
        exit 1
      fi
    '';
    security-sudo-cache = ''
      /usr/bin/grep -Fqx 'Defaults timestamp_timeout=-1' \
        /etc/sudoers.d/10-nix-darwin-extra-config
    '';
  };
}
