{
  nixpkgs.allowedUnfree = [ "exegol" ];

  flake.modules.homeManager.exegol =
    { pkgs, ... }:
    let
      repository = "docker.io/nwodtuhs/exegol";
      image = "${repository}@sha256:f9875cff15de4fe238ed020b6c19f423e05d46aa5c262076ef4a0b4b9078c622";

      exegol = pkgs.exegol.overridePythonAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace exegol/config/ConstantConfig.py \
            --replace-fail '[IMAGE_NAME, COMMUNITY_IMAGE_NAME]' '[IMAGE_NAME, COMMUNITY_IMAGE_NAME, "${repository}"]'
          substituteInPlace exegol/utils/DockerUtils.py \
            --replace-fail 'networks.list(names=network_name, filters=filter)' 'networks.list(filters=filter)' \
            --replace-fail '"cap_add": model.config.getCapabilities()' '"cap_add": [*model.config.getCapabilities(), "NET_RAW"]'
          substituteInPlace exegol/model/ContainerConfig.py \
            --replace-fail 'host_config.get("ExtraHosts", [])' 'host_config.get("ExtraHosts") or []'
        '';
      });
    in
    {
      home.packages = [
        (pkgs.writeShellScriptBin "exegol" ''
          set -e
          export DOCKER_HOST="unix://$XDG_RUNTIME_DIR/podman/podman.sock"
          if ! podman image exists ${image}; then
            podman pull ${image}
          fi
          podman tag ${image} ${repository}:free
          exec ${pkgs.lib.getExe exegol} "$@"
        '')
      ];
    };
}
