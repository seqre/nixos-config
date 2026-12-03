{ ... }:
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
      server_url = "https://hs.lab.seqre.dev";
      dns = {
        magic_dns = true;
        base_domain = "ts.lab.seqre.dev";
        nameservers.global = [ "1.1.1.1" "9.9.9.9" ];
      };
    };
  };
}
