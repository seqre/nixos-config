{ ... }:

let
  # gf's WireGuard peer (wireguard.nix) may only use Jellyfin.
  gf = "10.100.0.4";
  proxy = { port, allowGf ? false }: ''
    @allowed {
      remote_ip 192.168.0.0/24 10.100.0.0/24 100.64.0.0/10
      ${if allowGf then "" else "not remote_ip ${gf}"}
    }
    handle @allowed {
      reverse_proxy http://localhost:${toString port}
    }
    handle { abort }
  '';
  localOnly = port: proxy { inherit port; };
in
{
  networking.firewall.allowedTCPPorts = [ 80 443 ];

  services.caddy = {
    enable = true;
    virtualHosts = {
      "todo.lab.seqre.dev".extraConfig          = localOnly 2137;
      "n8n.lab.seqre.dev".extraConfig           = localOnly 5678;
      "bazarr.lab.seqre.dev".extraConfig        = localOnly 6767;
      "radarr.lab.seqre.dev".extraConfig        = localOnly 7878;
      "lab.seqre.dev".extraConfig               = localOnly 8080;
      "jellyfin.lab.seqre.dev".extraConfig      = proxy { port = 8096; allowGf = true; };
      "hs.lab.seqre.dev".extraConfig            = ''
        reverse_proxy http://localhost:8888
      '';
      "sonarr.lab.seqre.dev".extraConfig        = localOnly 8989;
      "transmission.lab.seqre.dev".extraConfig  = localOnly 9091;
      "prowlarr.lab.seqre.dev".extraConfig      = localOnly 9696;
      "paperless.lab.seqre.dev".extraConfig     = localOnly 28981;
    };
  };
}
