# The owner's account: per-user settings (Dock, Finder, Homebrew) apply to it.
{ config, ... }:
let
  inherit (config.flake.meta) owner;
in
{
  flake.modules.darwin.owner = {
    users.users.${owner.username}.home = "/Users/${owner.username}";
    system.primaryUser = owner.username;
  };
}
