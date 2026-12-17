{ config, ... }:

let
  # Health checks hit each service on localhost, so a Tailscale DNS or Caddy hiccup doesn't turn every tile red;
  # the tile itself still opens the public hostname.
  site = title: sub: icon: port: {
    inherit title icon;
    url = "https://${sub}.lab.seqre.dev";
    check-url = "http://127.0.0.1:${toString port}";
  };
in
{
  services.glance = {
    enable = true;
    settings.pages = [
      {
        name = "Home";
        columns = [
          {
            size = "small";
            widgets = [
              {
                type = "clock";
                hour-format = "24h";
                timezones = [ { timezone = "UTC"; label = "UTC"; } ];
              }
              { type = "calendar"; first-day-of-week = "monday"; }
              {
                type = "server-stats";
                servers = [
                  {
                    type = "local";
                    name = "seculab";
                    # /home, /nix and /swap are subvolumes of the same btrfs as /, /boot is the ESP.
                    hide-mountpoints-by-default = true;
                    mountpoints = {
                      "/" = { name = "system"; hide = false; };
                      "/data" = { name = "data"; hide = false; };
                    };
                  }
                ];
              }
            ];
          }
          {
            size = "full";
            widgets = [
              {
                type = "search";
                autofocus = true;
                search-engine = "google";
                new-tab = true;
                bangs = [
                  { title = "Nix packages"; shortcut = "!nix"; url = "https://search.nixos.org/packages?channel=unstable&query={QUERY}"; }
                  { title = "NixOS options"; shortcut = "!opt"; url = "https://search.nixos.org/options?channel=unstable&query={QUERY}"; }
                  { title = "GitHub"; shortcut = "!gh"; url = "https://github.com/search?q={QUERY}&type=repositories"; }
                  { title = "YouTube"; shortcut = "!yt"; url = "https://www.youtube.com/results?search_query={QUERY}"; }
                ];
              }
              {
                type = "monitor";
                cache = "1m";
                title = "Services";
                same-tab = true;
                sites = [
                  (site "Jellyfin" "jellyfin" "si:jellyfin" 8096)
                  (site "Paperless-ngx" "paperless" "si:paperlessngx" config.services.paperless.port)
                  (site "Transmission" "transmission" "si:transmission" 9091)
                  (site "Prowlarr" "prowlarr" "auto-invert sh:prowlarr-dark" 9696)
                  (site "Sonarr" "sonarr" "si:sonarr" 8989)
                  (site "Radarr" "radarr" "si:radarr" 7878)
                  (site "Bazarr" "bazarr" "auto-invert sh:bazarr-dark" 6767)
                  (site "n8n" "n8n" "si:n8n" 5678)
                  (site "eventually" "todo" "mdi:checkbox-marked-outline" config.services.eventually.port)
                  {
                    title = "Headscale";
                    url = "https://hs.lab.seqre.dev/health";
                    check-url = "http://127.0.0.1:${toString config.services.headscale.port}/health";
                    icon = "auto-invert sh:headscale-dark";
                  }
                ];
              }
              { type = "hacker-news"; limit = 15; collapse-after = 5; }
            ];
          }
          {
            size = "small";
            widgets = [
              {
                type = "bookmarks";
                groups = [
                  {
                    title = "Homelab";
                    links = [
                      { title = "Router"; url = "http://192.168.0.1"; }
                      { title = "nixos-config"; url = "https://github.com/seqre/nixos-config"; }
                    ];
                  }
                  {
                    title = "Nix";
                    links = [
                      { title = "Packages"; url = "https://search.nixos.org/packages?channel=unstable"; }
                      { title = "NixOS options"; url = "https://search.nixos.org/options?channel=unstable"; }
                      { title = "Home Manager options"; url = "https://home-manager-options.extranix.com/?release=master"; }
                    ];
                  }
                ];
              }
              {
                type = "releases";
                cache = "1d";
                show-source-icon = true;
                collapse-after = 5;
                repositories = [
                  "jellyfin/jellyfin"
                  "paperless-ngx/paperless-ngx"
                  "Sonarr/Sonarr"
                  "Radarr/Radarr"
                  "Prowlarr/Prowlarr"
                  "morpheus65535/bazarr"
                  "juanfont/headscale"
                  "n8n-io/n8n"
                  "0xERR0R/blocky"
                  "glanceapp/glance"
                ];
              }
            ];
          }
        ];
      }
    ];
  };
}
