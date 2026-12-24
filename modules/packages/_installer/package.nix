{
  age,
  gitMinimal,
  gum,
  jq,
  nixos-install,
  writeShellApplication,
}:
writeShellApplication {
  name = "custom-installtools";

  runtimeInputs = [
    age
    gitMinimal
    gum
    jq
    nixos-install
  ];

  text = builtins.readFile ./install-script.sh;
}
