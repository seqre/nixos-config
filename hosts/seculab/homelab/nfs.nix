{ ... }:
{
  users.users.nfs = {
    isNormalUser = false;
    uid = 990;
    group = "nfs";
  };
  users.groups.nfs.gid = 990;

  systemd.tmpfiles.rules = [
    "d /export     0755 nfs nfs - -"
    "d /export/nas 0755 nfs nfs - -"
  ];

  services.nfs.server = {
    enable = true;
    statdPort = 4000;
    lockdPort = 4001;
    mountdPort = 4002;
    exports = ''
      /export		192.168.0.0/24(rw,fsid=0,no_subtree_check) 10.100.0.0/24(rw,fsid=0,no_subtree_check) 100.64.0.0/10(rw,fsid=0,no_subtree_check)
      /export/nas	192.168.0.0/24(rw,all_squash,anonuid=990,anongid=990,nohide,insecure,sync,no_subtree_check) 10.100.0.0/24(rw,all_squash,anonuid=990,anongid=990,nohide,insecure,sync,no_subtree_check) 100.64.0.0/10(rw,all_squash,anonuid=990,anongid=990,nohide,insecure,sync,no_subtree_check)
    '';
  };

  fileSystems."/export/nas" = {
    device = "/data/general";
    fsType = "none";
    options = [ "bind" ];
  };

  networking.firewall.allowedTCPPorts = [ 111 2049 4000 4001 4002 20048 ];
  networking.firewall.allowedUDPPorts = [ 111 2049 4000 4001 4002 20048 ];
}
