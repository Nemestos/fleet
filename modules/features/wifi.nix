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
    { config, host, ... }:
    let
      environmentFile = "wifi.env";
    in
    {
      networking.networkmanager = {
        enable = true;
        wifi.powersave = false;
        ensureProfiles = {
          environmentFiles = [ config.sops.templates.${environmentFile}.path ];
          profiles.home = {
            connection = {
              id = "home";
              type = "wifi";
              autoconnect-priority = 1;
            };
            wifi.ssid = "$WIFI_SSID";
            wifi-security = {
              key-mgmt = "sae";
              psk = "$WIFI_PASSWORD";
            };
          };
        };
      };

      sops = {
        secrets = {
          wifi-ssid = { };
          wifi-password = { };
        };
        templates.${environmentFile}.content = ''
          WIFI_SSID="${config.sops.placeholder.wifi-ssid}"
          WIFI_PASSWORD="${config.sops.placeholder.wifi-password}"
        '';
      };

      # Without a country, the kernel's world domain keeps 6 GHz closed.
      boot.extraModprobeConfig = "options cfg80211 ieee80211_regdom=${host.country}";
    };
}
