{
  # Dolphin's terminal panel is Konsole.
  den.aspects.plasma.konsole.provides.to-users.homeManager =
    { config, lib, ... }:
    let
      inherit (config.lib.stylix) colors;
      inherit (config.stylix) fonts;

      color = base: {
        Color = "${colors."${base}-rgb-r"},${colors."${base}-rgb-g"},${colors."${base}-rgb-b"}";
      };
      variants = name: bases: {
        ${name} = color bases.normal;
        "${name}Intense" = color bases.intense;
        "${name}Faint" = color bases.normal;
      };
      same = base: {
        normal = base;
        intense = base;
      };
    in
    {
      programs.konsole = {
        enable = true;
        defaultProfile = "Stylix";
        profiles.Stylix = {
          colorScheme = "Stylix";
          font = {
            inherit (fonts.monospace) name;
            size = fonts.sizes.terminal;
          };
        };
        customColorSchemes.Stylix = lib.mergeAttrsList (
          [ { General.Description = "Stylix"; } ]
          ++ lib.mapAttrsToList variants {
            Background = same "base00";
            Foreground = same "base05";
            Color0 = {
              normal = "base00";
              intense = "base03";
            };
            Color1 = same "base08";
            Color2 = same "base0B";
            Color3 = same "base0A";
            Color4 = same "base0D";
            Color5 = same "base0E";
            Color6 = same "base0C";
            Color7 = {
              normal = "base05";
              intense = "base07";
            };
          }
        );
      };
    };
}
