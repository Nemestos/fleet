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
      inherit (config.programs.firefox) profiles profilesPath;
      inherit (config.stylix.targets.firefox) profileNames;

      wallpapers = [
        "mix/future-town.jpg"
        "mix/wolf.jpg"
        "painting/View_from_Kersal_Moor.jpg"
        "photography/White-Mountain.jpg"
        "photography/daniel-leone-v7daTKlZzaw.jpg"
        "photography/ferns-green.jpg"
        "photography/forest-6.jpg"
        "photography/lantern.jpg"
        "photography/waterfall-3.jpg"
        "pixelart/dock.png"
        "pixelart/leaves-hard-pixelated.png"
      ];
      wallpaperCollection = pkgs.fetchFromGitHub {
        owner = "AngelJumbo";
        repo = "gruvbox-wallpapers";
        rev = "4975e050e2d1ef21a999a77e2416879b7b3b4cf5";
        # The whole repository weighs 1.5 GB.
        sparseCheckout = map (wallpaper: "/wallpapers/${wallpaper}") wallpapers;
        nonConeMode = true;
        hash = "sha256-IcHeU0SjxD+0biLgSkBKgnre8iixXDdVrbU0DpcGNdA=";
      };
      wallpaperRule = index: wallpaper: ''
        @container style(--wallpaper: ${toString index}) {
          body { background: url("wallpapers/${wallpaper}") center / cover fixed !important; }
        }
      '';

      chromeDirectory = pkgs.linkFarm "firefox-chrome" {
        wallpapers = "${wallpaperCollection}/wallpapers";
        "userContent.css" = pkgs.writeText "userContent.css" ''
          @property --wallpaper {
            syntax: "<integer>";
            inherits: true;
            initial-value: 0;
          }

          @-moz-document url-prefix("about:home"), url-prefix("about:newtab") {
            :root {
              --background-color-box: ${withHashtag.base01} !important;
              --color-accent-primary: ${withHashtag.base0D} !important;
              --wallpaper: random(0, ${toString (lib.length wallpapers - 1)}, 1);
            }

            ${lib.concatStrings (lib.imap0 wallpaperRule wallpapers)}
          }
        '';
      };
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
          Weather = false;
          Widgets.Enabled = false;
        };
        Preferences = {
          "browser.newtabpage.activity-stream.default.sites" = locked "";
          "browser.newtabpage.activity-stream.hideLogo" = locked true;
          "toolkit.legacyUserProfileCustomizations.stylesheets" = locked true;
        };
      };

      # Firefox's sandbox lets pages read this directory but not the store, where
      # Home Manager's links lead.
      home.activation.firefoxHomePage = lib.hm.dag.entryAfter [ "linkGeneration" ] (
        lib.concatMapStrings (name: ''
          run ${lib.getExe pkgs.rsync} --recursive --copy-links --checksum --delete --chmod=D755,F644 \
            ${chromeDirectory}/ ${lib.escapeShellArg "${config.home.homeDirectory}/${profilesPath}/${profiles.${name}.path}/chrome/"}
        '') profileNames
      );
    };
}
