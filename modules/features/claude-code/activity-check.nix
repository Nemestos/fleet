{
  perSystem =
    { pkgs, ... }:
    {
      checks.status-line-activity =
        pkgs.runCommand "status-line-activity" { nativeBuildInputs = [ pkgs.jq ]; }
          ''
            substitute ${./activity-test/transcript.jsonl} transcript.jsonl \
              --replace-fail @fiveMinutesAgo@ "$(date --utc --date='5 minutes ago' +%Y-%m-%dT%H:%M:%S.000Z)"
            jq --null-input --raw-input --raw-output --from-file ${./activity.jq} transcript.jsonl > actual.txt
            diff --unified ${./activity-test/expected.txt} actual.txt
            touch $out
          '';
    };
}
