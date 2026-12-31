{
  den.aspects.hdr-toggle.homeManager =
    { lib, pkgs, ... }:
    let
      hdr-toggle = pkgs.writeShellApplication {
        name = "hdr-toggle";
        runtimeInputs = [
          pkgs.jq
          pkgs.kdePackages.libkscreen
          pkgs.libnotify
        ];
        text = ''
          outputs=$(kscreen-doctor --json | jq '[.outputs[] | select(.enabled and has("hdr"))]')
          if jq --exit-status 'any(.hdr)' <<< "$outputs" > /dev/null; then
            action=disable
            message="HDR désactivé"
          else
            action=enable
            message="HDR activé"
          fi

          mapfile -t settings < <(
            jq --raw-output --arg action "$action" \
              '.[].name | "output.\(.).hdr.\($action)", "output.\(.).wcg.\($action)"' <<< "$outputs"
          )
          kscreen-doctor "''${settings[@]}"

          # The monitor goes black for a few seconds, longer than KDE's on-screen display lasts.
          notify-send --app-name=HDR --icon=video-display --transient --expire-time=8000 "$message"
        '';
      };
    in
    {
      programs.plasma.hotkeys.commands.hdr-toggle = {
        name = "Activer ou désactiver le HDR";
        key = "Meta+H";
        command = lib.getExe hdr-toggle;
      };
    };
}
