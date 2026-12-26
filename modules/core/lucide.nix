{ stdenvNoCC, fetchurl }:
stdenvNoCC.mkDerivation {
  name = "lucide-font-1.89.0";
  src = fetchurl {
    url = "https://registry.npmjs.org/lucide-static/-/lucide-static-1.89.0.tgz";
    hash = "sha256-SNNWfNEI0ozmrHHQiNaOXpqmcutGRD1mxi1zbbYgtgY=";
  };
  installPhase = "install -Dm644 font/lucide.ttf $out/share/fonts/truetype/lucide.ttf";
}
