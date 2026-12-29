{
  lib,
  buildNpmPackage,
  fetchFromGitHub,
  nodejs_24,
}:
buildNpmPackage rec {
  pname = "feynman";
  version = "0.5.92";

  src = fetchFromGitHub {
    owner = "companion-inc";
    repo = "feynman";
    tag = "v${version}";
    hash = "sha256-KVuNEBCwkLXP3OKrIv26Nzz9hCE4KmXe+NNts+lZ53E=";
  };

  nodejs = nodejs_24;

  npmDepsHash = "sha256-JvTqN1/XY5K21d06Ehfuo0V43itJPwbTTJGF0AwBWEE=";

  meta = {
    description = "Open source AI research agent built on Pi and alphaXiv";
    homepage = "https://github.com/companion-inc/feynman";
    license = lib.licenses.mit;
    mainProgram = "feynman";
    platforms = lib.platforms.unix;
  };
}
