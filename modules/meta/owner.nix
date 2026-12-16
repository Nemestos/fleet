{ config, lib, ... }:
{
  flake.tests.owner = {
    # A new owner edits this file only (README, Usage).
    "test no other module names the owner's account" = {
      expr = map (file: lib.removePrefix "${toString ../.}/" (toString file)) (
        lib.filter (
          file:
          file != ./owner.nix
          && lib.hasInfix (lib.toLower config.flake.meta.owner.username) (
            lib.toLower (builtins.readFile file)
          )
        ) (lib.filesystem.listFilesRecursive ../.)
      );
      expected = [ ];
    };
  };

  flake.meta.owner = {
    username = "nemestos";
    uid = 501;
    name = "Léo Turpin";
    email = "perso@leoturpin.fr";
    repo = "github.com/Nemestos/fleet";
    # In 1Password.
    sshPublicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIE7u53lRWXrgwVAWvHmWppOK5HCXl4tHAiKUwsoXlgm0";
  };
}
