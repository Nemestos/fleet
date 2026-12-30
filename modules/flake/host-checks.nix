{ inputs, lib, ... }:
{
  perSystem =
    { system, ... }:
    let
      hosts = (inputs.self.darwinConfigurations or { }) // (inputs.self.nixosConfigurations or { });
      buildableHosts = lib.filterAttrs (_: host: host.pkgs.stdenv.hostPlatform.system == system) hosts;
    in
    {
      checks = lib.mapAttrs' (
        name: host: lib.nameValuePair "host-${name}" host.config.system.build.toplevel
      ) buildableHosts;
    };
}
