# Declares `flake.meta`, the shared values every module can read (see owner.nix). Declaring
# it lets several files each define part of it.
{ lib, ... }:
{
  options.flake.meta = lib.mkOption {
    type = lib.types.lazyAttrsOf lib.types.anything;
    default = { };
    description = "Values shared by all modules.";
  };
}
