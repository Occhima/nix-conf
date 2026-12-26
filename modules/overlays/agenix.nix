{ inputs, ... }: {
  flake.overlays.agenix = inputs.agenix.overlays.default;
}
