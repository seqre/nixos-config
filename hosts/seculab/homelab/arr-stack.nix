{ lib, ... }:

let
  # echo -n "key" > /etc/nixos/secrets/arr-apikey  (baked into the Nix store; use agenix for full secrecy)
  apikey = lib.removeSuffix "\n" (builtins.readFile "/etc/nixos/secrets/arr-apikey");
  authSettings = {
    auth.apikey = apikey;
    auth.method = "External";
    auth.required = "DisabledForLocalAddresses";
  };
in
{
  services.prowlarr = {
    enable = true;
    settings = authSettings;
    dataDir = "/data/services/prowlarr/data";
  };

  services.flaresolverr.enable = true;

  services.radarr = {
    enable = true;
    settings = authSettings;
    dataDir = "/data/services/radarr/data";
  };

  services.sonarr = {
    enable = true;
    settings = authSettings;
    dataDir = "/data/services/sonarr/data";
  };

  services.bazarr = {
    enable = true;
    dataDir = "/data/services/bazarr/data";
  };
}
