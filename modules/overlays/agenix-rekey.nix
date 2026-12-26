{ inputs, ... }: {
  flake.overlays.agenix-rekey = inputs.agenix-rekey.overlays.default;
}
