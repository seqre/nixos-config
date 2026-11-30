{ ... }:
{
  systemd.tmpfiles.rules = [
    "d /data/services/ollama        0755 ollama ollama - -"
    "d /data/services/ollama/models 0755 ollama ollama - -"
  ];

  services.ollama = {
    enable = true;
    host = "0.0.0.0";
    openFirewall = true;
    syncModels = true;
    user = "ollama";
    group = "ollama";
    modelsDir = "/data/services/ollama/models";
    loadModels = [
      "lfm2.5-thinking:1.2b"
      "qwen3:0.6b"
      "qwen3:0.6b-q4_K_M"
    ];
  };
}
