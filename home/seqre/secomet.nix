# Home Manager for seqre, secomet only. Imported by ../seqre.nix on the host of the same name.
{ pkgs, ... }:

{
  # The built-in camera only works through PipeWire/libcamera; Firefox's direct V4L2 path would open the raw CAMSS
  # nodes (no image processing). Ubuntu set this in the snap's user.js; a policy default works for any profile.
  programs.firefox.policies.Preferences."media.webrtc.camera.allow-pipewire" = {
    Value = true;
    Status = "default";
  };

  # GNOME Settings → Region → Formats. Overrides the LC_* variables inside the GNOME session, so keep it in step with
  # i18n.extraLocaleSettings in hosts/secomet/default.nix.
  dconf.settings."org/gnome/system/locale".region = "pl_PL.UTF-8";

  home.packages = with pkgs; [
    # Types its transcriptions through ydotool (programs.ydotool in hosts/secomet/default.nix).
    handy
  ];

  home.shellAliases = {
    # Wake-on-LAN for secorbit through its USB-C hub NIC (hosts/secorbit/always-on.nix). The packet is sent by seculab,
    # which is on the home LAN and reachable over Tailscale, so this works from any network.
    wake-secorbit = "ssh seculab wakeonlan 10:98:19:55:18:35";
  };
}
