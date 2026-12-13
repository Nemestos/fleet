# Nix itself is managed by Determinate Nix (installer + determinate-nixd): flakes enabled,
# automatic garbage collection, its own /etc/nix/nix.conf. nix-darwin must not manage it.
{
  flake.modules.darwin.nix.nix.enable = false;
}
