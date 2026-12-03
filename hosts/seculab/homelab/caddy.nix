{ ... }:

let
  localOnly = port: ''
    @allowed remote_ip 192.168.0.0/24 10.100.0.0/24 100.64.0.0/10
    handle @allowed {
      reverse_proxy http://localhost:${toString port}
    }
    handle { abort }
  '';
in
{
  networking.firewall.allowedTCPPorts = [ 80 443 ];

  services.caddy = {
    enable = true;
    logFormat = "level DEBUG";
    virtualHosts = {
      "todo.lab.seqre.dev".extraConfig          = localOnly 2137;
      "jellyserr.lab.seqre.dev".extraConfig     = localOnly 5055;
      "n8n.lab.seqre.dev".extraConfig           = localOnly 5678;
      "bazarr.lab.seqre.dev".extraConfig        = localOnly 6767;
      "radarr.lab.seqre.dev".extraConfig        = localOnly 7878;
      "olivetin.lab.seqre.dev".extraConfig      = localOnly 8000;
      "lab.seqre.dev".extraConfig               = localOnly 8080;
      "jellyfin.lab.seqre.dev".extraConfig      = localOnly 8096;
      "hs.lab.seqre.dev".extraConfig            = ''
        reverse_proxy http://localhost:8888
      '';
      "sonarr.lab.seqre.dev".extraConfig        = localOnly 8989;
      "cockpit.lab.seqre.dev".extraConfig       = localOnly 9090;
      "transmission.lab.seqre.dev".extraConfig  = localOnly 9091;
      "owncloud.lab.seqre.dev".extraConfig      = localOnly 9200;
      "prowlarr.lab.seqre.dev".extraConfig      = localOnly 9696;
      "paperless.lab.seqre.dev".extraConfig     = localOnly 28981;
    };
  };
}
