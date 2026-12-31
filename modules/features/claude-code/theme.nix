{
  den.aspects.claude-code.theme.homeManager =
    { config, lib, ... }:
    let
      inherit (config.lib.stylix) colors;
      inherit (colors) withHashtag;

      channel = base: name: lib.toInt colors."${base}-rgb-${name}";
      tint =
        percentage: base:
        let
          mix = name: (channel "base00" name * (100 - percentage) + channel base name * percentage) / 100;
        in
        "rgb(${toString (mix "r")},${toString (mix "g")},${toString (mix "b")})";
    in
    {
      programs.claude-code.settings.theme = "custom:stylix";

      home.file.".claude/themes/stylix.json".text = builtins.toJSON {
        name = "Stylix";
        # The terminal's own colours, which Stylix also sets.
        base = "dark-ansi";
        overrides = {
          claude = withHashtag.base09;
          text = withHashtag.base05;
          inverseText = withHashtag.base00;
          inactive = withHashtag.base03;
          subtle = withHashtag.base03;
          promptBorder = withHashtag.base03;

          diffAdded = tint 20 "base0B";
          diffAddedDimmed = tint 12 "base0B";
          diffAddedWord = tint 40 "base0B";
          diffRemoved = tint 20 "base08";
          diffRemovedDimmed = tint 12 "base08";
          diffRemovedWord = tint 40 "base08";

          userMessageBackground = withHashtag.base01;
          userMessageBackgroundHover = withHashtag.base02;
          bashMessageBackgroundColor = withHashtag.base01;
          memoryBackgroundColor = withHashtag.base01;
          composerSidebarBackground = withHashtag.base01;
          selectionBg = withHashtag.base02;
        };
      };
    };
}
