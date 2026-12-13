{ inputs, ... }:
{
  # Enables `flake.modules.<class>.<name>`: where features publish their modules.
  imports = [ inputs.flake-parts.flakeModules.modules ];

  systems = [ "aarch64-darwin" ];
}
