# Security baseline: application firewall in stealth mode, sudo with Touch ID (also in tmux).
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
