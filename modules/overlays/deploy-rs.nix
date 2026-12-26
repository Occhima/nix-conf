{ inputs, ... }: {
  flake.overlays.deploy-rs = inputs.deploy-rs.overlays.default;
}
