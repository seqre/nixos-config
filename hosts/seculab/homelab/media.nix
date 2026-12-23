# The `media` group gives the media services shared write access to /data/media and Transmission's downloads, so Radarr
# and Sonarr can hardlink and remove downloads and Bazarr and Jellyfin can save subtitles next to the videos. Each
# service keeps its own user and group; `media` is a supplementary group, which still grants access under the modules'
# PrivateUsers= (it shows as `nogroup` inside the service). The directories are setgid, so new files inherit group
# `media`, and umask 002 makes them group-writable. The services' state directories are 0700.
#
# Files must be group `media` and group-writable; to fix existing ones:
#   sudo chgrp -R media /data/media /data/services/transmission/{Downloads,.incomplete}
#   sudo chmod -R g+rwX /data/media /data/services/transmission/{Downloads,.incomplete}
#   sudo find /data/media /data/services/transmission/{Downloads,.incomplete} -type d -exec chmod g+s {} +
{ lib, ... }:

let
  members = [
    "radarr"
    "sonarr"
    "bazarr"
    "jellyfin"
    "transmission"
  ];
in
{
  users.groups.media.gid = 2000;
  users.users = lib.genAttrs members (_: {
    extraGroups = [ "media" ];
  });

  # mkForce: the modules set their own UMask. Transmission ignores UMask= and applies the umask from its settings.
  systemd.services = lib.genAttrs [ "radarr" "sonarr" "bazarr" "jellyfin" ] (_: {
    serviceConfig.UMask = lib.mkForce "0002";
  });
  services.transmission.settings.umask = "002";

  systemd.tmpfiles.rules = [
    "d /data/media        2775 root   media - -"
    "d /data/media/movies 2775 radarr media - -"
    "d /data/media/shows  2775 sonarr media - -"
  ];
}
