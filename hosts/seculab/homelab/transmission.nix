{ pkgs, ... }:
{
  systemd.tmpfiles.rules = [
    "d /data/services/transmission/.incomplete 2775 transmission media - -"
    "d /data/services/transmission/Downloads 2775 transmission media - -"
  ];

  services.transmission = {
    enable = true;
    package = pkgs.transmission_4;
    webHome = pkgs.flood-for-transmission;
    home = "/data/services/transmission";
    settings = {
      peer-port = 51413;
      rpc-host-whitelist = "transmission.lab.seqre.dev";
    };
  };

  networking.firewall.allowedTCPPorts = [ 51413 ];
  networking.firewall.allowedUDPPorts = [ 51413 ];
}
