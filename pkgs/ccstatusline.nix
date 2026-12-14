# Not in nixpkgs. The npm release is a single bundled script with no dependencies, so it is
# wrapped as published, as its own pinned global install does, rather than rebuilt (its build
# needs Bun and its lockfile).
{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  nodejs,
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

  meta = {
    description = "Customizable status line for Claude Code";
    homepage = "https://github.com/sirmalloc/ccstatusline";
    changelog = "https://github.com/sirmalloc/ccstatusline/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    inherit (nodejs.meta) platforms;
    mainProgram = "ccstatusline";
  };
})
