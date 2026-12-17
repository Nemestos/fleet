{ config, lib, ... }:
let
  inherit (config.flake.meta) owner;
in
{
  flake.modules.darwin.owner = {
    users = {
      # Lets nix-darwin manage the existing account (its shell); it is never deleted.
      knownUsers = [ owner.username ];
      users.${owner.username} = {
        inherit (owner) uid;
        home = "/Users/${owner.username}";
      };
    };
    system.primaryUser = lib.mkDefault owner.username;
  };
}
