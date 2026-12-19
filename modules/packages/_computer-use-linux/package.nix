{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  makeWrapper,
  wayland,
  grim,
  wtype,
  at-spi2-core,
  glib,
}:
rustPlatform.buildRustPackage (finalAttrs: {
  pname = "computer-use-linux";
  version = "0.7.72";

  src = fetchFromGitHub {
    owner = "agent-sh";
    repo = "computer-use-linux";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ESWR4LSfLPTVvm6Q9euY3Fstal5TJ91zStksNV0DITo=";
  };

  cargoHash = "sha256-JWlVKPcfA+BTlYkwiii7/E1lYlCxBsuVccRLSbtFpJ0=";

  nativeBuildInputs = [
    pkg-config
    makeWrapper
  ];
  buildInputs = [ wayland ];

  doCheck = false;

  postFixup = ''
    wrapProgram $out/bin/computer-use-linux \
      --prefix PATH : ${
        lib.makeBinPath [
          grim
          wtype
          at-spi2-core
          glib
        ]
      }
  '';

  meta = {
    description = "Native Linux desktop control for AI agents over MCP and CLI";
    homepage = "https://github.com/agent-sh/computer-use-linux";
    license = lib.licenses.mit;
    mainProgram = "computer-use-linux";
    platforms = lib.platforms.linux;
  };
})
