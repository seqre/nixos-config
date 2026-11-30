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
}
