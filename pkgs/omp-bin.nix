# nixpkgs' omp builds from source (Rust and Bun) and is not in the binary cache.
{
  lib,
  stdenvNoCC,
  fetchurl,
  versionCheckHook,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "omp-bin";
  version = "19.7.0";

  # SHA256SUMS.txt of the release.
  src = fetchurl {
    url = "https://github.com/can1357/oh-my-pi/releases/download/v${finalAttrs.version}/omp-darwin-arm64";
    hash = "sha256-85IUfvg23hmCN12Ds0Sb85T8re8PW4ScAI5mDheupqs=";
  };

  dontUnpack = true;
  # Stripping invalidates the signature: macOS then kills omp at launch.
  dontStrip = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/bin/omp
    runHook postInstall
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  # `nix run nixpkgs#nix-update -- --flake omp-bin`
  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Coding agent with the IDE wired in (Oh My Pi), prebuilt release binary";
    homepage = "https://omp.sh";
    changelog = "https://github.com/can1357/oh-my-pi/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    platforms = [ "aarch64-darwin" ];
    mainProgram = "omp";
  };
})
