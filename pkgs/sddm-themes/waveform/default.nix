{ stdenvNoCC }:
stdenvNoCC.mkDerivation {
  name = "sddm-waveform-theme";
  src = ./.;
  installPhase = ''
    mkdir -p $out/share/sddm/themes/waveform
    cp Main.qml metadata.desktop $out/share/sddm/themes/waveform/
  '';
}
