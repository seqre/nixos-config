{ inputs, pkgs, ... }:
let
  # nixpkgs-unstable jumped to v3.4.2 which requires a manual migration step from v2.20.15 first.
  # Use stable's v2.19.6 (what was running before) until the migration is done — module too, since
  # the unstable module also uses v3-only manage.py arguments.
  pkgs-stable = inputs.nixpkgs-stable.legacyPackages.${pkgs.system};
in
{
  disabledModules = [ "services/misc/paperless.nix" ];
  imports = [ "${inputs.nixpkgs-stable}/nixos/modules/services/misc/paperless.nix" ];

  services.paperless = {
    enable = true;
    package = pkgs-stable.paperless-ngx;
    # echo -n "password" > /etc/nixos/secrets/paperless-admin.passwd
    passwordFile = "/etc/nixos/secrets/paperless-admin.passwd";
    dataDir = "/data/services/paperless/data";
    mediaDir = "/data/services/paperless/media";
    consumptionDirIsPublic = true;
    configureTika = true;
    domain = "paperless.lab.seqre.dev";
    settings = {
      PAPERLESS_CONSUMER_IGNORE_PATTERN = [ ".DS_STORE/*" "desktop.ini" ];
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
