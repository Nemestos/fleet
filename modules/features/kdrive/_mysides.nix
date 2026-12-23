{ fetchFromGitHub, mysides }:
# nixpkgs repackages the upstream x86_64 binary, which needs Rosetta.
mysides.overrideAttrs {
  version = "1.0.1-unstable-2024-02-16";
  src = fetchFromGitHub {
    owner = "mosen";
    repo = "mysides";
    rev = "355d010b61c4ad36fcdd84b0f9e6ec530369bd1b";
    hash = "sha256-aAZOGeU8lvMPxBIHKbNNe5WVHvSfRpjgnqJ6qV4Jw00=";
  };
  nativeBuildInputs = [ ];
  unpackPhase = null;
  dontBuild = false;
  buildPhase = ''
    runHook preBuild
    $CC -fobjc-arc -framework Foundation -framework CoreServices src/main.m -o mysides
    runHook postBuild
  '';
  installPhase = ''
    runHook preInstall
    install -Dm755 mysides -t $out/bin
    runHook postInstall
  '';
}
