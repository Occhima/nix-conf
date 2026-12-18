{
  lib,
  appimageTools,
  fetchurl,
  makeWrapper,
  grim,
  wlrctl,
  wtype,
  wl-clipboard,
  xdg-utils,
  xdotool,
}:
let
  pname = "opensky";
  version = "0.8.0";
  src = fetchurl {
    url = "https://github.com/saadkamal/opensky/releases/download/v${version}/Opensky-${version}-linux-x64.AppImage";
    hash = "sha256-wpKCLstSpnNUJKOkc2+sawjhKdq4C4dilNxO2edAPHg=";
  };
  contents = appimageTools.extract { inherit pname version src; };
in
appimageTools.wrapType2 {
  inherit pname version src;

  nativeBuildInputs = [ makeWrapper ];

  extraInstallCommands = ''
    wrapProgram $out/bin/opensky \
      --prefix PATH : ${
        lib.makeBinPath [
          grim
          wlrctl
          wtype
          wl-clipboard
          xdg-utils
          xdotool
        ]
      }
    install -Dm644 ${contents}/opensky.desktop $out/share/applications/opensky.desktop
    substituteInPlace $out/share/applications/opensky.desktop --replace-quiet 'Exec=AppRun' 'Exec=opensky'
    cp -r ${contents}/usr/share/icons $out/share/ 2>/dev/null || true
  '';

  meta = {
    description = "Open-source AI desktop agent controlled by voice or text";
    homepage = "https://github.com/saadkamal/opensky";
    license = lib.licenses.mit;
    mainProgram = "opensky";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
