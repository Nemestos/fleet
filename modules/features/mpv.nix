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
      # Otherwise the menu is unreadable in a small window.
      scriptOpts.context_menu.scale_with_window = false;
    };
  };
}
