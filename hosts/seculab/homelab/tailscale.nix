{ config, lib, ... }:

let
  serverUrl = "https://hs.lab.seqre.dev";
  # seculab's tailnet address.
  tailnetIp = "100.64.0.1";
  # Every Caddy hostname except headscale's own, which clients reach at its public address.
  labHosts = lib.filter (name: name != lib.removePrefix "https://" serverUrl) (
    lib.attrNames config.services.caddy.virtualHosts
  );
in
{
  # common.nix enables tailscale; headscale runs the control server locally.

  # Subnet router for the home LAN. headscale has no autoApprovers policy, so the route is approved once by hand:
  # `headscale nodes approve-routes -i <seculab's node ID> -r 192.168.0.0/24`.
  services.tailscale = {
    useRoutingFeatures = "server";
    extraSetFlags = [ "--advertise-routes=192.168.0.0/24" ];
  };

  services.headscale = {
    enable = true;
    address = "127.0.0.1";
    port = 8888;
    settings = {
      server_url = serverUrl;
      dns = {
        magic_dns = true;
        base_domain = "ts.lab.seqre.dev";
        nameservers.global = [ "1.1.1.1" "9.9.9.9" ];
        # The lab sites over the tailnet (Caddy allows 100.64.0.0/10).
        extra_records = map (name: {
          inherit name;
          type = "A";
          value = tailnetIp;
        }) labHosts;
      };
    };
  };
}
