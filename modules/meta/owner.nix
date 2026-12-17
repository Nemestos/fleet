{ config, lib, ... }:
{
  flake.tests.owner = {
    # A new owner edits this file only (README, Usage).
    "test no other file names the owner's account" =
      let
        root = ../..;
        # Links are left out (their targets are read); secrets/ is ciphertext.
        files = lib.fileset.difference (lib.fileset.fileFilter (file: file.type == "regular") root) (
          lib.fileset.unions [
            ./owner.nix
            (root + "/secrets")
          ]
        );
        namesOwner =
          file:
          lib.hasInfix (lib.toLower config.flake.meta.owner.username) (lib.toLower (builtins.readFile file));
      in
      {
        expr = map (lib.path.removePrefix root) (lib.filter namesOwner (lib.fileset.toList files));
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
