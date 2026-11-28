{ lib, stdenvNoCC, fetchurl, unzip }:

let
  main = fetchurl {
    url = "https://hyperos.mi.com/font-download/MiSans.zip";
    hash = "sha256-tqofyCcDWSJhLfjt825WCbyhxUQeJc1XVyIEVpt7gdk=";
  };
  level3 = fetchurl {
    url = "https://hyperos.mi.com/font-download/MiSans_L3.zip";
    hash = "sha256-Rn/gFx7J6iHZJaupwDKxp3Wj51bEWPB156LuV1aLDHk=";
  };
in
stdenvNoCC.mkDerivation {
  pname = "misans-desktop";
  version = "4.009";
  dontUnpack = true;
  nativeBuildInputs = [ unzip ];
  installPhase = ''
    runHook preInstall
    dir="$out/share/fonts/truetype"
    mkdir -p "$dir"
    unzip -p ${main} 'MiSans/*/MiSansVF.ttf' > "$dir/MiSansVF.ttf"
    unzip -p ${level3} 'MiSans L3/MiSans L3.ttf' > "$dir/MiSansL3.ttf"
    runHook postInstall
  '';
  meta = {
    homepage = "https://hyperos.mi.com/font/";
    license = lib.licenses.unfree;
    platforms = lib.platforms.all;
  };
}
