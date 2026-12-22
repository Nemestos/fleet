{ den, ... }:
{
  den.aspects.ssh = {
    includes = [ den.aspects.secrets ];

    homeManager =
      { config, user, ... }:
      let
        privateKeyFile = "${config.home.homeDirectory}/.ssh/id_ed25519";
      in
      {
        sops.secrets.ssh-private-key.path = privateKeyFile;
        home.file."${privateKeyFile}.pub".text = "${user.sshPublicKey}\n";
      };
  };
}
