{ inputs, ... }:
{
  imports = [ inputs.eventually.nixosModules.default ];

  # Data in /var/lib/private/eventually (DynamicUser); its admin account is already in the database.
  services.eventually = {
    enable = true;
    port = 2137;
    publicUrl = "https://todo.lab.seqre.dev";
    # openssl rand -hex 32 > /etc/nixos/secrets/eventually-secret-key
    secretKeyFile = "/etc/nixos/secrets/eventually-secret-key";
    # Caddy only serves todo.lab.seqre.dev to the LAN/tailnet (localOnly), so skip the login screen.
    autoLoginUser = "admin";
  };
}
