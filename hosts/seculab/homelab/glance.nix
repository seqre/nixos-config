{ ... }:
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
              { type = "weather"; location = "Kraków, Poland"; }
              { type = "repository"; repository = "cot-rs/cot"; pull-requests-limit = 5; }
            ];
          }
          {
            size = "full";
            widgets = [
              { type = "search"; autofocus = true; search-engine = "google"; }
              {
                type = "monitor";
                cache = "30s";
                title = "Services";
                sites = [
                  { title = "Jellyfin";      url = "https://jellyfin.lab.seqre.dev";     icon = "si:jellyfin"; }
                  { title = "Paperless-ngx"; url = "https://paperless.lab.seqre.dev";    icon = "si:paperlessngx"; }
                  { title = "Transmission";  url = "https://transmission.lab.seqre.dev"; icon = "si:transmission"; }
                  { title = "OliveTin";      url = "https://olivetin.lab.seqre.dev";     icon = "sh:olivetin-light"; }
                  { title = "Homebox";       url = "https://homebox.lab.seqre.dev";      icon = "sh:homebox-light"; }
                  { title = "Home Assistant"; url = "https://homeassistant.lab.seqre.dev"; icon = "si:homeassistant"; }
                  { title = "Prowlarr";      url = "https://prowlarr.lab.seqre.dev";     icon = "sh:prowlarr-light"; }
                  { title = "Sonarr";        url = "https://sonarr.lab.seqre.dev";       icon = "si:sonarr"; }
                  { title = "Radarr";        url = "https://radarr.lab.seqre.dev";       icon = "si:radarr"; }
                  { title = "Jellyseerr";    url = "https://jellyseerr.lab.seqre.dev";   icon = "sh:jellyseerr-light"; }
                  { title = "Bazarr";        url = "https://bazarr.lab.seqre.dev";       icon = "sh:bazarr-light"; }
                  { title = "Cockpit";       url = "https://cockpit.lab.seqre.dev";      icon = ""; }
                  { title = "n8n";           url = "https://n8n.lab.seqre.dev";          icon = ""; }
                  { title = "eventually";    url = "https://todo.lab.seqre.dev";         icon = ""; }
                ];
              }
              { type = "hacker-news"; }
            ];
          }
          {
            size = "small";
            widgets = [
              { type = "to-do"; }
            ];
          }
        ];
      }
    ];
  };
}
