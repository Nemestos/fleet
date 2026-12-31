{ fetchFromGitHub }:
{
  category,
  wallpapers,
  hash,
}:
let
  collection = fetchFromGitHub {
    owner = "AngelJumbo";
    repo = "gruvbox-wallpapers";
    rev = "4975e050e2d1ef21a999a77e2416879b7b3b4cf5";
    # The whole repository weighs 1.5 GB.
    sparseCheckout = map (wallpaper: "/wallpapers/${category}/${wallpaper}") wallpapers;
    nonConeMode = true;
    inherit hash;
  };
in
"${collection}/wallpapers/${category}"
