{
  den.aspects.headphone-equalizer.nixos =
    { pkgs, ... }:
    let
      autoEqRevision = "7ae0f56d53074872b028649617a22bbb4232feb7";
      dt900ProXCorrection = pkgs.fetchurl {
        name = "dt-900-pro-x-parametric-eq.txt";
        url = "https://raw.githubusercontent.com/jaakkopasanen/AutoEq/${autoEqRevision}/results/oratory1990/over-ear/Beyerdynamic%20DT%20900%20Pro%20X/Beyerdynamic%20DT%20900%20Pro%20X%20ParametricEQ.txt";
        hash = "sha256-gp4b5VoOKS5K+iExf2Go86d2aeAYG/KMtdb809UqzKg=";
      };
    in
    {
      services.pipewire.extraConfig.pipewire."20-headphone-equalizer"."context.modules" = [
        {
          name = "libpipewire-module-filter-chain";
          args = {
            "node.description" = "K7 + EQ";
            "media.name" = "K7 + EQ";
            "filter.graph".nodes = [
              {
                type = "builtin";
                name = "equalizer";
                label = "param_eq";
                config.filename = dt900ProXCorrection;
              }
            ];
            "audio.channels" = 2;
            "audio.position" = [
              "FL"
              "FR"
            ];
            "capture.props" = {
              "node.name" = "headphone_equalizer";
              "media.class" = "Audio/Sink";
            };
            "playback.props" = {
              "node.name" = "headphone_equalizer_output";
              "node.passive" = true;
              "target.object" = "alsa_output.usb-GuangZhou_FiiO_Electronics_Co._Ltd_FiiO_K7-00.analog-stereo";
              # Unplugging the K7 must not send its correction to another output.
              "node.dont-fallback" = true;
              "node.linger" = true;
            };
          };
        }
      ];
    };
}
