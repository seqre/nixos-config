{ ... }:
{
  networking.firewall.allowedTCPPorts = [ 53 ];
  networking.firewall.allowedUDPPorts = [ 53 ];

  services.blocky = {
    enable = true;
    settings = {
      upstreams.groups.default = [
        "https://cloudflare-dns.com/dns-query"
        "tcp-tls:1.1.1.1:853"
        "tcp-tls:1.0.0.1:853"
        "1.1.1.1"
        "1.0.0.1"
        "https://dns.quad9.net/dns-query"
        "tcp-tls:dns.quad9.net"
        "9.9.9.9"
      ];

      bootstrapDns = {
        upstream = "https://one.one.one.one/dns-query";
        ips = [ "1.1.1.1" "1.0.0.1" ];
      };

      customDNS.mapping = {
        "lab.seqre.dev" = "192.168.0.100";
      };

      blocking = {
        denylists.ads = [
          "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts"
          "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/wildcard/pro.txt"
        ];
        clientGroupsBlock.default = [ "ads" ];
      };
    };
  };
}
