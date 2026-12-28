{
  lib,
  rustPlatform,
  fetchFromGitHub,
  aws-lc,
  pkg-config,
  oniguruma,
  openssl,
  sqlite,
  zstd,
}:
rustPlatform.buildRustPackage rec {
  pname = "jcode";
  version = "1.12.0-unstable-2026-12-27";

  src = fetchFromGitHub {
    owner = "1jehuang";
    repo = "jcode";
    rev = "493748ef4eee8dd5a6264096829ff8fd6bd38fb8";
    hash = "sha256-3IFprAhjrdnQaijw1YNdyLpa/UZPDGVWXaeu+E71eBQ=";
  };

  cargoHash = "sha256-LUpJOv45KnZBIO3XK05Znc93nW1Ln/d1PHAN0fjJ5gs=";

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    aws-lc
    oniguruma
    openssl
    sqlite
    zstd
  ];

  env = {
    JCODE_BUILD_GIT_HASH = lib.substring 0 9 src.rev;
    JCODE_BUILD_GIT_DATE = "2026-12-27 16:14:43 +0000";
    JCODE_BUILD_GIT_ON_MAIN = "1";
    JCODE_BUILD_GIT_TAG = "v1.12.0-63-g493748ef4";
  };

  cargoBuildFlags = [
    "--bin"
    "jcode"
  ];

  cargoTestFlags = [
    "--bin"
    "jcode"
  ];

  meta = with lib; {
    description = "Fast TUI coding agent with multi-model and tool support";
    homepage = "https://github.com/1jehuang/jcode";
    license = licenses.mit;
    platforms = platforms.linux;
    mainProgram = "jcode";
  };
}
