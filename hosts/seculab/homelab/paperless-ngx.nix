{ inputs, pkgs, ... }:
let
  # v3 (nixpkgs-unstable) can only be reached from exactly v2.20.15. Step 1 of 2: run nixos-26.05's
  # v2.20.15 so its migrations apply, module too, since the unstable module uses v3-only manage.py
  # arguments. Step 2 drops this override. Backup from before: /data/backups/paperless-20261217.
  pkgs-stable = inputs.nixpkgs-stable.legacyPackages.${pkgs.stdenv.hostPlatform.system};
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
