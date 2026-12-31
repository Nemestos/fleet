{
  den.aspects.mpv.homeManager = {
    stylix.targets.mpv.enable = true;

    # By default, mpv already renders with Vulkan and maps HDR to the peak
    # brightness the compositor reports.
    programs.mpv = {
      enable = true;
      defaultProfiles = [ "high-quality" ];
      config = {
        hwdec = "auto";
        deband = true;
        video-sync = "display-resample";
      };
    };
  };
}
