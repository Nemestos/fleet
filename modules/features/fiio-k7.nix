{
  den.aspects.fiio-k7.nixos.services.pipewire.wireplumber.extraConfig."51-fiio-k7"."monitor.alsa.rules" =
    [
      {
        matches = [ { "node.name" = "~alsa_output.usb-GuangZhou_FiiO_Electronics_Co._Ltd_FiiO_K7-.*"; } ];
        # The margin PipeWire keeps for USB devices adds 11 ms. Remove this line if the sound starts to crackle.
        actions.update-props."api.alsa.disable-batch" = true;
      }
    ];
}
