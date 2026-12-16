# Values shared by all modules, typed: a missing or misspelt field fails at evaluation, with its name.
{ lib, ... }:
let
  inherit (lib) mkOption types;
in
{
  options.flake.meta.owner = mkOption {
    description = "Who owns the fleet: their macOS account and their identity in git.";
    type = types.submodule {
      options = {
        username = mkOption {
          type = types.str;
          description = "macOS account name (`whoami`).";
        };
        uid = mkOption {
          type = types.int;
          description = "Its uid (`id -u`).";
        };
        name = mkOption {
          type = types.str;
          description = "Full name, for git.";
        };
        email = mkOption {
          type = types.str;
          description = "Email, for git.";
        };
        repo = mkOption {
          type = types.str;
          description = "The fleet's repository, as worktrunk names it (`github.com/<account>/fleet`).";
        };
        sshPublicKey = mkOption {
          type = types.nullOr types.str;
          default = null;
          description = "The SSH key that signs commits (`ssh-add -L`); null disables signing.";
        };
      };
    };
  };
}
