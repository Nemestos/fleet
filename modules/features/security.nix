{
  flake.modules.darwin.security = {
    networking.applicationFirewall = {
      enable = true;
      enableStealthMode = true;
    };

    security.pam.services.sudo_local = {
      touchIdAuth = true;
      reattach = true;
    };
  };
}
