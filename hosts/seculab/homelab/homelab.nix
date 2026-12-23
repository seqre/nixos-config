{ ... }:
{
  imports = [
    ./arr-stack.nix
    ./blocky.nix
    ./caddy.nix
    ./eventually.nix
    ./glance.nix
    # TODO: ./home-assistant.nix  — needs hardware (Z-Wave/Zigbee dongle)
    # TODO: ./homebox.nix
    ./jellyfin.nix
    ./kea.nix
    ./media.nix
    ./n8n.nix
    ./nfs.nix
    ./ollama.nix
    ./paperless-ngx.nix
    ./rustdesk.nix
    ./tailscale.nix
    ./transmission.nix
    ./wireguard.nix
  ];
}
