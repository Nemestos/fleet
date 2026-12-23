{
  foreground,
  git,
  jq,
  lib,
  writeShellApplication,
}:
writeShellApplication {
  name = "claude-status-line";
  runtimeInputs = [
    git
    jq
  ];
  runtimeEnv = {
    activity_filter = ./activity.jq;
  }
  // lib.genAttrs [
    "base04"
    "base06"
    "base08"
    "base09"
    "base0A"
    "base0B"
    "base0C"
    "base0D"
    "base0E"
  ] foreground;
  text = builtins.readFile ./status-line.sh;
}
