{ ... }:

{
  # Disable the NixOS firewall and use the hand-written ruleset below.
  networking.firewall.enable = false;
  networking.nat.enable = false;

  networking.nftables.enable = true;
  # Check the ruleset with `nft -c` at build time.
  networking.nftables.checkRuleset = true;

  networking.nftables.tables = {
    filter = {
      family = "inet";

      content = ''
        chain input {
          type filter hook input priority filter; policy drop;

          ct state vmap { established : accept, related : accept, invalid : drop }

          iifname "lo" accept

          # ICMP / ICMPv6 needed for a healthy network (PMTU, ND, ping).
          ip protocol icmp icmp type {
            echo-request, destination-unreachable, time-exceeded, parameter-problem
          } limit rate 20/second accept
          ip6 nexthdr icmpv6 icmpv6 type {
            echo-request, destination-unreachable, packet-too-big, time-exceeded,
            parameter-problem, nd-router-solicit, nd-router-advert,
            nd-neighbor-solicit, nd-neighbor-advert
          } limit rate 20/second accept

          # Services offered to the LAN.
          iifname "br-lan" jump lan_input

          # DHCP replies from the ISP to our DHCP client.
          iifname "wan0" udp sport 67 udp dport 68 accept
        }

        chain lan_input {
          tcp dport 22 accept comment "SSH"
          udp dport 53 accept comment "DNS"
          tcp dport 53 accept comment "DNS"
          udp dport 67 accept comment "DHCP"
        }

        chain forward {
          type filter hook forward priority filter; policy drop;

          ct state vmap { established : accept, related : accept, invalid : drop }

          # LAN may reach the internet, but nothing from the WAN may start a connection in.
          iifname "br-lan" oifname "wan0" accept

          # To forward a port later, allow it here and add a DNAT rule in the nat table, e.g.
          # iifname "wan0" oifname "br-lan" ip daddr 192.168.10.20 tcp dport 443 ct status dnat accept
        }

        chain output {
          type filter hook output priority filter; policy accept;
        }
      '';
    };

    nat = {
      family = "ip";

      content = ''
        chain prerouting {
          type nat hook prerouting priority dstnat; policy accept;
          # iifname "wan0" tcp dport 443 dnat to 192.168.10.20
        }

        chain postrouting {
          type nat hook postrouting priority srcnat; policy accept;
          oifname "wan0" ip saddr 192.168.10.0/24 masquerade
        }
      '';
    };
  };
}
