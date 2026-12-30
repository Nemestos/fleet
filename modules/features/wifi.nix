{ lib, ... }:
{
  den.schema.host.imports = [
    {
      options.country = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "FR";
        description = "ISO 3166 code of the country the machine is in.";
      };
    }
  ];

  den.aspects.wifi.nixos =
    { host, ... }:
    {
      networking.networkmanager = {
        enable = true;
        wifi.powersave = false;
      };

      # Without a country, the kernel's world domain keeps 6 GHz closed.
      boot.extraModprobeConfig = "options cfg80211 ieee80211_regdom=${host.country}";
    };
}
