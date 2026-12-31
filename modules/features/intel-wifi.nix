{
  # 1 is "active". With the default, 2, the card may still sleep when NetworkManager turns power
  # saving off, because that setting only covers the connection.
  den.aspects.intel-wifi.nixos.boot.extraModprobeConfig = "options iwlmvm power_scheme=1";
}
