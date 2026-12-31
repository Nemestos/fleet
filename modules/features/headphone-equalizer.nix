{
  den.aspects.headphone-equalizer.nixos =
    { pkgs, ... }:
    let
      # oratory1990's preset for the DT 900 Pro X, with softer cuts at 220 Hz (-2.4) and 6350 Hz (-5.5):
      # https://github.com/opra-project/OPRA/tree/main/database/vendors/beyerdynamic/products/dt900_pro_x
      dt900ProXCorrection =
        { preamp, bassGain }:
        pkgs.writeText "dt-900-pro-x-parametric-eq.txt" ''
          Preamp: ${preamp} dB
          Filter 1: ON PK Fc 47 Hz Gain -2.1 dB Q 0.60
          Filter 2: ON LSC Fc 105 Hz Gain ${bassGain} dB Q 0.71
          Filter 3: ON PK Fc 220 Hz Gain -1.2 dB Q 0.50
          Filter 4: ON PK Fc 2600 Hz Gain -1.8 dB Q 2.50
          Filter 5: ON PK Fc 3800 Hz Gain 2.2 dB Q 1.40
          Filter 6: ON PK Fc 6350 Hz Gain -3.5 dB Q 2.00
          Filter 7: ON PK Fc 9000 Hz Gain 1.0 dB Q 2.00
          Filter 8: ON HSC Fc 11000 Hz Gain 1.0 dB Q 0.71
        '';

      equalizedOutput =
        {
          name,
          description,
          correction,
        }:
        {
          name = "libpipewire-module-filter-chain";
          args = {
            "node.description" = description;
            "media.name" = description;
            "filter.graph".nodes = [
              {
                type = "builtin";
                name = "equalizer";
                label = "param_eq";
                config.filename = correction;
              }
            ];
            "audio.channels" = 2;
            "audio.position" = [
              "FL"
              "FR"
            ];
            "capture.props" = {
              "node.name" = name;
              "media.class" = "Audio/Sink";
            };
            "playback.props" = {
              "node.name" = "${name}_output";
              "node.passive" = true;
              "target.object" = "alsa_output.usb-GuangZhou_FiiO_Electronics_Co._Ltd_FiiO_K7-00.analog-stereo";
              # Unplugging the K7 must not send its correction to another output.
              "node.dont-fallback" = true;
              "node.linger" = true;
            };
          };
        };
    in
    {
      services.pipewire.extraConfig.pipewire."20-headphone-equalizer"."context.modules" = [
        (equalizedOutput {
          name = "headphone_equalizer";
          description = "K7 Musique et films";
          correction = dt900ProXCorrection {
            preamp = "-7.0";
            bassGain = "6.5";
          };
        })
        (equalizedOutput {
          name = "headphone_equalizer_games";
          description = "K7 Jeux";
          correction = dt900ProXCorrection {
            preamp = "-3.5";
            bassGain = "2.5";
          };
        })
      ];
    };
}
