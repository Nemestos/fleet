{
  den.aspects.firefox-home-page.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.lib.stylix.colors) withHashtag;
      inherit (config.stylix) fonts targets;
      inherit (config.programs.firefox) profiles profilesPath;

      motifs = {
        constellation = ''
          <path d="M170 700 250 760 340 735 420 810 530 790" fill="none" stroke="${withHashtag.base02}" stroke-width="1.5"/>
          <g fill="${withHashtag.base03}"><circle cx="170" cy="700" r="4"/><circle cx="250" cy="760" r="3"/><circle cx="420" cy="810" r="3"/><circle cx="530" cy="790" r="4"/></g>
          <circle cx="340" cy="735" r="5" fill="${withHashtag.base0C}"/>
        '';
        hills = ''
          <path d="M0 880Q400 760 800 870T1600 840V1000H0Z" fill="${withHashtag.base01}" opacity=".5"/>
          <path d="M0 950Q500 860 1000 940T1600 920V1000H0Z" fill="${withHashtag.base01}"/>
        '';
        moon = ''
          <circle cx="1310" cy="760" r="46" fill="${withHashtag.base0A}" opacity=".5"/>
          <circle cx="1290" cy="748" r="44" fill="${withHashtag.base00}"/>
        '';
        orbits = ''
          <g fill="none" stroke="${withHashtag.base02}" stroke-width="1.5"><circle cx="1600" cy="1000" r="180"/><circle cx="1600" cy="1000" r="300"/><circle cx="1600" cy="1000" r="420"/></g>
          <circle cx="1388" cy="788" r="9" fill="${withHashtag.base0D}"/>
        '';
        sunset = ''
          <path d="M750 900a50 50 0 0 1 100 0Z" fill="${withHashtag.base09}" opacity=".5"/>
          <path d="M700 910H900M760 922H840" stroke="${withHashtag.base02}" stroke-width="2"/>
        '';
      };
      image =
        motif:
        "data:image/svg+xml,"
        + lib.strings.escapeURL ''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 1000">${motif}</svg>'';
      backgroundRule = index: motif: ''
        @container style(--background: ${toString index}) {
          body { background-image: url("${image motif}") !important; }
        }
      '';

      styleSheet = pkgs.writeText "userContent.css" ''
        @property --background {
          syntax: "<integer>";
          inherits: true;
          initial-value: 0;
        }

        @-moz-document url-prefix("about:home"), url-prefix("about:newtab") {
          :root {
            --background: random(0, ${toString (lib.length (lib.attrNames motifs) - 1)}, 1);
            --background-color-box: ${withHashtag.base01} !important;
            --color-accent-primary: ${withHashtag.base0D} !important;
            --text-color: ${withHashtag.base05} !important;
          }

          body {
            background-position: bottom !important;
            font-family: "${fonts.sansSerif.name}" !important;
          }

          .personalizeButtonWrapper { display: none !important; }

          ${lib.concatStrings (lib.imap0 backgroundRule (lib.attrValues motifs))}
        }
      '';
      locked = Value: {
        inherit Value;
        Status = "locked";
      };
    in
    {
      programs.firefox.policies = {
        FirefoxHome = {
          # Otherwise Firefox Sync brings back the choices of other devices.
          Locked = true;
          Highlights = false;
          SponsoredStories = false;
          SponsoredTopSites = false;
          Stories = false;
          TopSites = false;
          Weather = false;
          Widgets.Enabled = false;
        };
        Preferences = {
          # The address bar still suggests these sites.
          "browser.newtabpage.activity-stream.default.sites" = locked "";
          "browser.newtabpage.activity-stream.hideLogo" = locked true;
          "toolkit.legacyUserProfileCustomizations.stylesheets" = locked true;
        };
      };

      # On macOS, Firefox's sandbox hides the store from pages, so `userContent`,
      # which links to it, has no effect.
      home.activation.firefoxHomePage = lib.hm.dag.entryAfter [ "linkGeneration" ] (
        lib.concatMapStrings (name: ''
          run install -D -m 644 ${styleSheet} ${lib.escapeShellArg "${config.home.homeDirectory}/${profilesPath}/${profiles.${name}.path}/chrome/userContent.css"}
        '') targets.firefox.profileNames
      );
    };
}
