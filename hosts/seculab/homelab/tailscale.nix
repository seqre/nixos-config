{ ... }:
{
  # common.nix enables tailscale; headscale runs the control server locally.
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
