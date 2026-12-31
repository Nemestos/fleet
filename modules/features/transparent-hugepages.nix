{
  # With the default, `defer+madvise`, reclaim can stall the machine once memory is fragmented:
  # https://github.com/CachyOS/CachyOS-Settings/issues/344
  den.aspects.transparent-hugepages.nixos.boot.kernel.sysfs.kernel.mm.transparent_hugepage.defrag =
    "madvise";
}
