# Settings shared by every host. Imported for all hosts by mkHost in flake.nix, which also sets networking.hostName
# from the host's directory name (hosts/<name>).
{ ... }:

{
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [
      "root"
      "seqre"
    ];
  };

  time.timeZone = "Europe/Warsaw";
  services.xserver.xkb.layout = "pl";

  services.tailscale.enable = true;

  # This flake is /etc/nixos on every host, owned by root. safe.directory lets other users (seqre) run read-only git
  # commands (log, diff, status) there without sudo.
  programs.git = {
    enable = true;
    config.safe.directory = "/etc/nixos";
  };
}
