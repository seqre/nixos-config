{ ... }:
{
  networking.firewall.allowedUDPPorts = [ 67 ];

  services.kea.dhcp4 = {
    enable = true;
    settings = {
      interfaces-config.interfaces = [ "eno1" ];
      valid-lifetime = 300;
      calculate-tee-times = true;
      subnet4 = [
        {
          id = 1;
          subnet = "192.168.0.0/24";
          pools = [ { pool = "192.168.0.100 - 192.168.0.200"; } ];
          reservations = [
            { hw-address = "48:9e:bd:51:95:db"; ip-address = "192.168.0.100"; }
            { hw-address = "10:98:19:55:18:35"; ip-address = "192.168.0.10";  }
          ];
        }
      ];
      option-data = [
        { name = "routers";            data = "192.168.0.1";                    always-send = true; }
        { name = "broadcast-address";  data = "192.168.0.255";                  always-send = true; }
        { name = "domain-name-servers"; data = "192.168.0.100, 192.168.0.1, 1.1.1.1"; always-send = true; }
        { name = "domain-name";        data = "lab.seqre.dev"; }
      ];
    };
  };
}
