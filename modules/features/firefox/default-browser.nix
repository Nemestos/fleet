{
  den.aspects.firefox.default-browser.homeManager =
    { lib, pkgs, ... }:
    let
      defaultbrowser = lib.getExe' pkgs.defaultbrowser "defaultbrowser";
    in
    {
      # macOS asks the user to confirm each change, so only request it when needed.
      home.activation.firefoxDefaultBrowser = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
        lib.hm.dag.entryAfter [ "writeBoundary" ] ''
          if ! ${defaultbrowser} | grep --quiet '^\* firefox$'; then
            run ${defaultbrowser} firefox || warnEcho "Could not make Firefox the default browser."
          fi
        ''
      );
    };
}
