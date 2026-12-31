{
  den.aspects.firefox-hdr.homeManager.programs.firefox.profiles.default.settings = {
    "gfx.color_management.hdr" = true;
    # On NVIDIA, HDR needs hardware decoding, and only Vulkan works in Firefox's sandbox.
    # Firefox 163 blocks this path on NVIDIA (bug 2076178): test HDR again when updating.
    "media.hardware-video-decoding-vulkan.enabled" = true;
    "media.hardware-video-decoding-vulkan.force-enabled" = true;
  };
}
