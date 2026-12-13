{
  flake.meta.owner = {
    username = "nemestos";
    uid = 501; # must match `id -u`
    name = "Léo Turpin";
    email = "perso@leoturpin.fr";
    # The SSH key in 1Password (`ssh-add -L`): signs commits; `null` disables signing.
    sshPublicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE7u53lRWXrgwVAWvHmWppOK5HCXl4tHAiKUwsoXlgm0";
  };
}
