{ ... }:
{
  services.paperless = {
    enable = true;
    # echo -n "password" > /etc/nixos/secrets/paperless-admin.passwd
    passwordFile = "/etc/nixos/secrets/paperless-admin.passwd";
    dataDir = "/data/services/paperless/data";
    mediaDir = "/data/services/paperless/media";
    consumptionDirIsPublic = true;
    configureTika = true;
    domain = "paperless.lab.seqre.dev";
    settings = {
      # v3 accepts duplicates and only flags them; keep v2's rejection, since files get re-dropped into the NFS share.
      PAPERLESS_CONSUMER_DELETE_DUPLICATES = true;
      # v3 enforces allowed hosts (otherwise only PAPERLESS_URL's); Glance health-checks it on 127.0.0.1.
      PAPERLESS_ALLOWED_HOSTS = "paperless.lab.seqre.dev,127.0.0.1";
      # Caddy terminates TLS; trust its X-Forwarded-Proto so generated links are https://. Paperless only listens on
      # 127.0.0.1, so nothing but Caddy (which overwrites the client's header) can set it.
      PAPERLESS_PROXY_SSL_HEADER = [ "HTTP_X_FORWARDED_PROTO" "https" ];
      PAPERLESS_OCR_LANGUAGE = "pol+eng";
      PAPERLESS_OCR_LANGUAGES = "pol";
      PAPERLESS_OCR_OUTPUT_TYPE = "pdfa";
      PAPERLESS_OCR_USER_ARGS = {
        optimize = 1;
        pdfa_image_compression = "lossless";
      };
    };
  };

  systemd.tmpfiles.rules = [
    "d /export/paperless-ingest 0755 nfs nfs - -"
  ];

  fileSystems."/export/paperless-ingest" = {
    device = "/data/services/paperless/data/consume";
    fsType = "none";
    options = [ "bind" ];
  };

  services.nfs.server.exports = ''
    /export/paperless-ingest	192.168.0.0/24(rw,all_squash,anonuid=990,anongid=990,nohide,insecure,sync,no_subtree_check)
  '';
}
