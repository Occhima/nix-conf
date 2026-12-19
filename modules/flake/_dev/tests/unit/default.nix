# This was stolen from : https://github.com/mstream/nix-chad/blob/main/test/default.nix
{
  lib,
  self,
  ...
}:
let
  loadTestSuite =
    suiteTitle: path:
    let
      suite = import path { inherit lib self; };
    in
    lib.mapAttrs' (title: test: lib.nameValuePair "test_${suiteTitle}_${title}" test) suite;
in
lib.concatMapAttrs loadTestSuite {
  helpers = ./testHelpers.nix;
  themeLib = ./testThemeLib.nix;
  outputs = ./testOutputs.nix;
}
