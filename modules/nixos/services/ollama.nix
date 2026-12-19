{
  flake.modules.nixos.ollama-cuda = { pkgs, ... }: {
    services.ollama = {
      enable = true;
      package = pkgs.ollama-cuda;
      host = "127.0.0.1";
      port = 11434;
      openFirewall = false;
      loadModels = [ "qwen3:0.6b" ];

      environmentVariables = {
        OLLAMA_NO_CLOUD = "1";
        OLLAMA_CONTEXT_LENGTH = "4096";
        OLLAMA_MAX_LOADED_MODELS = "1";
        OLLAMA_NUM_PARALLEL = "1";
        OLLAMA_KEEP_ALIVE = "2m";
      };
    };
  };
}
