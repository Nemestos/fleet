# The owner's account: per-user settings (Dock, Finder, Homebrew) apply to it. Listing it in
# `knownUsers` lets nix-darwin set its properties (the login shell, see fish.nix); the account
# already exists and is never deleted, and nothing is changed if the uid does not match.
{ config, ... }:
let
  inherit (config.flake.meta) owner;
in
{
  flake.modules.darwin.owner = {
    users = {
      knownUsers = [ owner.username ];
      users.${owner.username} = {
        inherit (owner) uid;
        home = "/Users/${owner.username}";
      };
    };
    system.primaryUser = owner.username;
  };
}
