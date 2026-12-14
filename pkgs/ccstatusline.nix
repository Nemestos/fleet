# Not in nixpkgs. The npm release is a single bundled script with no dependencies, so it is
# wrapped as published, as its own pinned global install does, rather than rebuilt (its build
# needs Bun and its lockfile).
{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  nodejs,
  runCommand,
  versionCheckHook,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "ccstatusline";
  version = "2.2.34";

  src = fetchurl {
    url = "https://registry.npmjs.org/ccstatusline/-/ccstatusline-${finalAttrs.version}.tgz";
    hash = "sha512-RREgeGegR19S4e8ukMzPf0E/2TZDuWTBT6iCT483TPP/7X6uqeGH16AUJEcaUsWDd9+3besf1B7ZCLyLJG81fw==";
  };

  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib/ccstatusline
    cp -r . $out/lib/ccstatusline
    makeWrapper ${lib.getExe nodejs} $out/bin/ccstatusline \
      --add-flags $out/lib/ccstatusline/dist/ccstatusline.js
    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  # `nix run nixpkgs#nix-update -- --flake ccstatusline`: the latest npm version and its hash.
  passthru.updateScript = nix-update-script { };

  # Renders a line from a sample Claude Code payload, offline. Only widgets whose output does not
  # depend on the clock, the repository or the network.
  passthru.tests.render =
    runCommand "ccstatusline-render"
      {
        nativeBuildInputs = [ finalAttrs.finalPackage ];
        config = builtins.toJSON {
          version = 4;
          colorLevel = 0;
          installation = {
            method = "self-managed";
            packageManager = "unknown";
          };
          lines = [
            [
              {
                id = "model";
                type = "model";
                rawValue = true;
              }
              {
                id = "sep1";
                type = "custom-text";
                customText = " | ";
              }
              {
                id = "context";
                type = "context-percentage";
                rawValue = true;
              }
              {
                id = "sep2";
                type = "custom-text";
                customText = " | ";
              }
              {
                id = "session";
                type = "session-usage";
                rawValue = true;
              }
            ]
          ];
        };
        payload = builtins.toJSON {
          session_id = "test";
          cwd = "/tmp";
          transcript_path = "/nonexistent";
          model = {
            id = "claude-opus-5-5";
            display_name = "Opus 5.5";
          };
          workspace.current_dir = "/tmp";
          context_window = {
            context_window_size = 200000;
            used_percentage = 42;
          };
          rate_limits.five_hour = {
            used_percentage = 17;
            resets_at = 4102444800;
          };
        };
        passAsFile = [
          "config"
          "payload"
        ];
      }
      ''
        export HOME=$TMPDIR
        # Strip colour codes; segments are padded with no-break spaces.
        line=$(ccstatusline --config "$configPath" < "$payloadPath" \
          | sed -e 's/\x1b\[[0-9;]*m//g' -e 's/\xc2\xa0/ /g')
        expected="Opus 5.5 | 42.0% | 17.0%"
        if [ "$line" != "$expected" ]; then
          echo "expected: '$expected'"
          echo "rendered: '$line'"
          exit 1
        fi
        touch $out
      '';

  meta = {
    description = "Customizable status line for Claude Code";
    homepage = "https://github.com/sirmalloc/ccstatusline";
    changelog = "https://github.com/sirmalloc/ccstatusline/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    inherit (nodejs.meta) platforms;
    mainProgram = "ccstatusline";
  };
})
