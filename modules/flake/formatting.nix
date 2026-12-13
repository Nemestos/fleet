# `nix fmt` formats and lints everything; `nix flake check` fails if anything is off.
#   nixfmt   official Nix formatter (RFC 166 style)
#   deadnix  unused bindings and arguments
#   statix   Nix anti-patterns
{ inputs, ... }:
{
  imports = [ inputs.treefmt-nix.flakeModule ];

  perSystem.treefmt = {
    programs = {
      nixfmt.enable = true;
      deadnix.enable = true;
      statix.enable = true;
    };
  };
}
