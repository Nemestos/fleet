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
  };
}
