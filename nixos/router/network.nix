{ ... }:

{
  networking.useNetworkd = true;
  networking.useDHCP = false;

  # Unbound does the resolving, so resolved isn't needed.
  services.resolved.enable = false;

  boot.kernel.sysctl = {
    "net.ipv4.conf.all.forwarding" = true;
    # No IPv6 on this router yet, so don't forward it.
    "net.ipv6.conf.all.forwarding" = false;
    # Strict reverse-path filtering drops spoofed source addresses.
    "net.ipv4.conf.all.rp_filter" = 1;
    "net.ipv4.conf.default.rp_filter" = 1;
  };

  systemd.network = {
    enable = true;

    # Give the ports stable names based on their MAC addresses, so the port
    # roles don't depend on the order in which the kernel finds the NICs.
    links = {
      "10-wan0" = {
        matchConfig.PermanentMACAddress = "aa:bb:cc:dd:ee:00"; # CHANGE ME
        linkConfig.Name = "wan0";
      };

      "10-lan0" = {
        matchConfig.PermanentMACAddress = "aa:bb:cc:dd:ee:01"; # CHANGE ME
        linkConfig.Name = "lan0";
      };

      "10-lan1" = {
        matchConfig.PermanentMACAddress = "aa:bb:cc:dd:ee:02"; # CHANGE ME
        linkConfig.Name = "lan1";
      };

      "10-lan2" = {
        matchConfig.PermanentMACAddress = "aa:bb:cc:dd:ee:02"; # CHANGE ME
        linkConfig.Name = "lan2";
      };

      "10-lan3" = {
        matchConfig.PermanentMACAddress = "aa:bb:cc:dd:ee:02"; # CHANGE ME
        linkConfig.Name = "lan3";
      };
    };

    # The LAN bridge
    netdevs."20-br-lan" = {
      netdevConfig = {
        Kind = "bridge";
        Name = "br-lan";
      };
    };

    networks = {
      "30-wan0" = {
        matchConfig.Name = "wan0";

        networkConfig = {
          DHCP = "ipv4";
          IPv6AcceptRA = false;
        };

        dhcpV4Config = {
          UseDNS = false;
          UseDomains = false;
          UseHostname = false;
          UseNTP = true;
        };

        # Boot counts as "online" only when the WAN has an address.
        linkConfig.RequiredForOnline = "routable";
      };

      "40-lan-ports" = {
        matchConfig.Name = "lan0 lan1 lan2 lan3";
        networkConfig.Bridge = "br-lan";
        linkConfig.RequiredForOnline = "no";
      };

      "50-br-lan" = {
        matchConfig.Name = "br-lan";
        address = [ "192.168.10.1/24" ];
        networkConfig = {
          # Assign the address even when no LAN cable is connected, so that
          # Kea and Unbound can bind to it at boot.
          ConfigureWithoutCarrier = true;
          IPv6AcceptRA = false;
        };
        linkConfig.RequiredForOnline = "no";
      };
    };
  };
}
