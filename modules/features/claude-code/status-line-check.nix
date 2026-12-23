{ lib, ... }:
{
  perSystem =
    { pkgs, ... }:
    let
      statusLine = pkgs.callPackage ./_status-line.nix { foreground = lib.id; };
    in
    {
      checks.status-line =
        pkgs.runCommand "status-line-check" { nativeBuildInputs = [ pkgs.gitMinimal ]; }
          ''
            git init --quiet --initial-branch=main project
            touch project/untracked

            substitute ${./status-line-test/transcript.jsonl} transcript.jsonl \
              --replace-fail @fiveMinutesAgo@ "$(date --utc --date='5 minutes ago' +%Y-%m-%dT%H:%M:%S.000Z)"
            # Half a minute of margin, since the remaining time is rounded down.
            substitute ${./status-line-test/input.json} input.json \
              --replace-fail @directory@ "$PWD/project" \
              --replace-fail @transcript@ "$PWD/transcript.jsonl" \
              --replace-fail @inTwoHours@ "$(date --date='2 hours 30 seconds' +%s)"

            ${lib.getExe statusLine} < input.json | tr --delete '\033' > actual.txt
            diff --unified ${./status-line-test/expected.txt} actual.txt
            touch $out
          '';
    };
}
