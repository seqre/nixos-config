{ config, lib, pkgs, ... }:

let
  serverUrl = "https://hs.lab.seqre.dev";
  # seculab's tailnet address.
  tailnetIp = "100.64.0.1";
  serverHost = lib.removePrefix "https://" serverUrl;
  # Every Caddy hostname except headscale's own, which clients reach at its public address. Tailscale answers
  # NXDOMAIN for names under a record without one of their own, so lab.seqre.dev, a parent of serverHost, stays
  # out too.
  labHosts = lib.filter (name: name != serverHost && !lib.hasSuffix ".${name}" serverHost) (
    lib.attrNames config.services.caddy.virtualHosts
  )
  # Not behind Caddy, but tailnet clients should still reach it directly rather than through the router.
  ++ lib.optional config.services.rustdesk-server.enable "rustdesk.lab.seqre.dev";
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
      # Without a policy every node reaches every other. seqre gets everything (including the 192.168.0.0/24
      # route); any user added later gets nothing until a rule names them.
      policy.path = pkgs.writeText "headscale-policy.json" (
        builtins.toJSON {
          groups."group:admin" = [ "seqre@" ];
          acls = [
            {
              action = "accept";
              src = [ "group:admin" ];
              dst = [ "*:*" ];
            }
          ];
        }
      );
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
