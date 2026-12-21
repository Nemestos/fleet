{
  den.aspects.determinate-nix = {
    # Determinate's daemon owns the Nix install and /etc/nix/nix.conf, so
    # nix-darwin must not manage them. `nix.*` options have no effect here;
    # custom settings go in /etc/nix/nix.custom.conf.
    darwin.nix.enable = false;
  };
}
