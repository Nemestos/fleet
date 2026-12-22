{
  den.aspects.firefox.home-page.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.lib.stylix.colors) withHashtag;
      inherit (config.programs.firefox) profiles profilesPath;

      wallpapers = [
        "A_Herefordshire_Lane.png"
        "bachlanschaft_hormann_1840.jpg"
        "Cat_at_Play.png"
        "Cavalli_al_guado_.jpg"
        "derniers_rayon_martin.jpg"
        "Driving_Home_The_Flock.png"
        "flower-basket.jpg"
        "idyllic-procession.jpg"
        "kirkham_abbey_prout.jpg"
        "Manchester_from_Kersal_Moor.jpg"
        "paysage_troyon.jpg"
        "pilot_mountains_sonntag.jpg"
        "The_Artists_Garden_at_Eragny.png"
        "The_Backwater.png"
        "View_from_Kersal_Moor.jpg"
        "View_of_Vent_in_the_Ventertal.jpg"
        "village-square.jpg"
        "washerwoman_on_the_danube_schindler.jpg"
      ];
      wallpaperCollection = pkgs.fetchFromGitHub {
        owner = "AngelJumbo";
        repo = "gruvbox-wallpapers";
        rev = "4975e050e2d1ef21a999a77e2416879b7b3b4cf5";
        # The whole repository weighs 1.5 GB.
        sparseCheckout = map (wallpaper: "/wallpapers/painting/${wallpaper}") wallpapers;
        nonConeMode = true;
        hash = "sha256-4h6EqLtqKrQLHVFt8zOtK0/KZQoKc4QzuCDveUKU6Zk=";
      };
      wallpaperRule = index: wallpaper: ''
        @container style(--wallpaper: ${toString index}) {
          body { background: url("wallpapers/${wallpaper}") center / cover fixed !important; }
        }
      '';

      chromeDirectory = pkgs.linkFarm "firefox-chrome" {
        wallpapers = "${wallpaperCollection}/wallpapers/painting";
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

            .top-site-outer .title .title-label {
              background: var(--background-color-box);
              border-radius: 6px;
              margin-inline: auto;
              max-width: 100%;
              min-height: 0 !important;
              padding: 2px 6px !important;
              width: fit-content !important;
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
      home.activation.firefoxHomePage = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
        run ${lib.getExe pkgs.rsync} --recursive --copy-links --checksum --delete --chmod=D755,F644 \
          ${chromeDirectory}/ ${lib.escapeShellArg "${config.home.homeDirectory}/${profilesPath}/${profiles.default.path}/chrome/"}
      '';
    };
}
