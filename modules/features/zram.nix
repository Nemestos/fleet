{
  den.aspects.zram.nixos = {
    zramSwap.enable = true;
    boot = {
      # The CachyOS kernel turns zswap on, which would compress pages a second time before zram.
      kernelParams = [ "zswap.enabled=0" ];
      kernel.sysctl."vm.swappiness" = 150;
    };
  };
}
