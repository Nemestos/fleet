{ inputs, lib, ... }:
{
  perSystem =
    { system, ... }:
    let
      buildableHosts = lib.filterAttrs (
        _: host: host.pkgs.stdenv.hostPlatform.system == system
      ) inputs.self.darwinConfigurations;
    in
    {
      checks = lib.mapAttrs' (name: host: lib.nameValuePair "host-${name}" host.system) buildableHosts;
    };
}
