{ pkgs, ... }:
{
  services.jellyfin = {
    enable = true;
    dataDir = "/data/services/jellyfin/data";
    configDir = "/data/services/jellyfin/config";
  };

  environment.systemPackages = [ pkgs.jellyfin-ffmpeg ];
}
