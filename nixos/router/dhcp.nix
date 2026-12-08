{ ... }:

{
  services.kea.dhcp4 = {
    enable = true;

    settings = {
      interfaces-config = {
        interfaces = [ "br-lan" ];
        # If br-lan isn't ready when Kea starts, retry instead of failing.
        service-sockets-max-retries = 30;
        service-sockets-retry-wait-time = 2000; # ms
      };

      lease-database = {
        type = "memfile";
        persist = true;
        name = "/var/lib/kea/dhcp4.leases";
        lfc-interval = 3600;
      };

      valid-lifetime = 43200; # 12h
      renew-timer = 21600; # 6h
      rebind-timer = 37800; # 10.5h

      # Answer DHCP for this subnet authoritatively (NAK clients that ask for a wrong address).
      authoritative = true;

      subnet4 = [
        {
          id = 1;
          subnet = "192.168.3.0/24";

          pools = [
            { pool = "192.168.3.100 - 192.168.3.199"; }
          ];

          option-data = [
            { name = "routers"; data = "192.168.3.1"; }
            { name = "domain-name-servers"; data = "192.168.3.1"; }
            { name = "domain-name"; data = "home.arpa"; }
            { name = "domain-search"; data = "home.arpa"; }
          ];

          # Fixed addresses: keep them outside the dynamic pool, and add a
          # matching name in dns.nix.
          reservations = [
            # {
            #   hw-address = "11:22:33:44:55:66";
            #   ip-address = "192.168.10.20";
            #   hostname = "nas";
            # }
          ];
        }
      ];
    };
  };
}
