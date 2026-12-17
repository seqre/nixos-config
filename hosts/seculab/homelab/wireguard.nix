{ ... }:
{
  networking.nat = {
    enable = true;
    externalInterface = "eno1";
    internalInterfaces = [ "wg0" ];
  };

  networking.wireguard.interfaces.wg0 = {
    ips = [ "10.100.0.1/24" ];
    listenPort = 51820;
    # git-ignored, lives inside the repo root but never committed
    privateKeyFile = "/etc/nixos/hosts/seculab/homelab/wireguard-private.key";
    peers = [
      { publicKey = "0fJYpQQ3KNX1pe18cjBD5AgYUUOv6P54HbdUyB72NRQ="; allowedIPs = [ "10.100.0.2/32" ]; } # secorbit
      { publicKey = "svZL2OEQQx9fVPzioOAxpfguT/ULMf3KsBvhJuREqBM="; allowedIPs = [ "10.100.0.3/32" ]; } # secomet
      { publicKey = "ELJ/EN0sDnx6V5GCqnElIJjgxUnyvhWngOh4JELIwC8="; allowedIPs = [ "10.100.0.4/32" ]; } # gf
    ];
  };

  networking.firewall.allowedUDPPorts = [ 51820 ];

  # gf (10.100.0.4) gets Jellyfin only. Here: nothing forwarded (no LAN, tailnet or internet through the tunnel), and
  # on seculab itself only DNS (blocky) and Caddy. caddy.nix then refuses every site but Jellyfin for gf. WireGuard
  # only accepts 10.100.0.4 from gf's key (allowedIPs above), so matching on the source address is safe.
  networking.firewall.extraCommands = ''
    iptables -N gf-in 2>/dev/null || iptables -F gf-in
    iptables -A gf-in -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
    iptables -A gf-in -p udp --dport 53 -j ACCEPT
    iptables -A gf-in -p tcp -m multiport --dports 53,80,443 -j ACCEPT
    iptables -A gf-in -j DROP
    iptables -I nixos-fw 1 -i wg0 -s 10.100.0.4 -j gf-in

    iptables -C FORWARD -i wg0 -s 10.100.0.4 -j DROP 2>/dev/null || iptables -I FORWARD 1 -i wg0 -s 10.100.0.4 -j DROP
  '';
  networking.firewall.extraStopCommands = ''
    iptables -D nixos-fw -i wg0 -s 10.100.0.4 -j gf-in 2>/dev/null || true
    iptables -F gf-in 2>/dev/null || true
    iptables -X gf-in 2>/dev/null || true
    iptables -D FORWARD -i wg0 -s 10.100.0.4 -j DROP 2>/dev/null || true
  '';
}
