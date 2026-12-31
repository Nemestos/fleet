{ den, ... }:
{
  den.aspects.wifi = {
    provides.to-users.includes = [ den.aspects.secrets ];

    nixos =
      { config, ... }:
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
      };
  };
}
