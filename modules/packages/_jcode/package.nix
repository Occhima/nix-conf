{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:
stdenv.mkDerivation rec {
  pname = "jcode";
  version = "1.6.1";

  src = fetchurl {
    url = "https://github.com/1jehuang/jcode/releases/download/v${version}/jcode-linux-x86_64.tar.gz";
    hash = "sha256-5KDJ5XbTtq3RkUc5ag05xPZlf6DikppF7AxmQ+1Bxfg=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [ autoPatchelfHook ];

  installPhase = ''
    install -Dm755 jcode-linux-x86_64.bin $out/bin/jcode
  '';

  meta = with lib; {
    description = "Fast TUI coding agent with multi-model and tool support";
    homepage = "https://github.com/1jehuang/jcode";
    license = licenses.mit;
    platforms = [ "x86_64-linux" ];
    mainProgram = "jcode";
    sourceProvenance = [ sourceTypes.binaryNativeCode ];
  };
}
