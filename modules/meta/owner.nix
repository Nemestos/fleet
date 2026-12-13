{
  flake.meta.owner = {
    username = "nemestos";
    uid = 501; # must match `id -u`
    name = "Léo Turpin";
    email = "perso@leoturpin.fr";
    # Public key of the SSH key in 1Password (`ssh-add -L`); signs commits once set.
    sshPublicKey = null;
  };
}
