{
  den.aspects.ssh-server = {
    nixos.services.openssh = {
      enable = true;
      settings = {
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        PermitRootLogin = "no";
      };
    };

    provides.to-users.user =
      { user, ... }:
      {
        openssh.authorizedKeys.keys = [ user.sshPublicKey ];
      };
  };
}
