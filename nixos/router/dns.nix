{ ... }:

{
  service.unbound = {
    enable = true;
    resolveLocalQueries = true;
    enableRootTrustAnchor = true;

    settings.server = {
      interface = [ "127.0.0.1" "::1" "192.168.3.1" ];
      ip-freebind = true;

      # Only answer the router and the LAN.
      access-control = [
        "127.0.0.0/8 allow"
        "192.168.10.0/24 allow"
      ];

      # Privacy and hardening.
      hide-identity = true;
      hide-version = true;
      qname-minimisation = true;
      harden-glue = true;
      harden-dnssec-stripped = true;

      # Don't let public names resolve to LAN addresses (DNS rebinding protection),
      # except for our own local zone.
      private-address = [
        "10.0.0.0/8"
        "172.16.0.0/12"
        "192.168.0.0/16"
        "169.254.0.0/16"
      ];

      private-domain = [
        ''"home.arpa."''
      ];

      # Cache popular names and refresh them before they expire.
      prefetch = true;

      # Local names. "static" means anything not listed here gets NXDOMAIN
      # instead of being sent to the internet.
      local-zone = [
        ''"home.arpa." static''
      ];

      local-data = [
        ''"rocinante.home.arpa. A 192.168.3.1"''
        ''"serenity.home.arpa. A 192.168.3.5"''
        ''"axiom.home.arpa. A 192.168.3.7"''
        ''"jarvis.home.arpa. A 192.168.3.10"''
      ];

      # Reverse (PTR) records
      local-data-ptr = [
        ''"192.168.3.1 rocinante.home.arpa."''
        ''"192.168.3.5 serenity.home.arpa."''
        ''"192.168.3.7 axiom.home.arpa."''
        ''"192.168.3.10 jarvis.home.arpa."''
      ];

      # Send queries to an upstream resolver
      forward-zone = [
        {
          name = ".";
          forward-addr = [
            "1.1.1.1"
            "9.9.9.9"
          ];
        }
      ];

      # Unbound module that applies the RPZ blocklists below.
      module-config = ''"respip validator iterator"'';

      rpz = [
        {
          # Your own exceptions, from /etc/unbound/allowlist.rpz (defined below).
          name = "allowlist.rpz.";
          zonefile = "/etc/unbound/allowlist.rpz";
          rpz-log = true;
          rpz-log-name = "allowlist";
        }
        {
          # Ads, tracking, malware and phishing (HaGeZi Pro). Unbound downloads it
          # and keeps it up to date.
          name = "hagezi-pro.rpz.";
          url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/rpz/pro.txt";
          zonefile = "/var/lib/unbound/hagezi-pro.rpz";
          rpz-log = true;
          rpz-log-name = "ads";
        }
        {
          # Adult websites (HaGeZi NSFW).
          name = "hagezi-nsfw.rpz.";
          url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/rpz/nsfw.txt";
          zonefile = "/var/lib/unbound/hagezi-nsfw.rpz";
          rpz-log = true;
          rpz-log-name = "adult";
        }
      ];
    };
  };

  # The allowlist. To unblock a site, add two lines for it (the second covers
  # its subdomains) and increase the serial number, then rebuild.
  # Don't put a dot at the end of these names: they are relative to the zone.
  environment.etc."unbound/allowlist.rpz".text = ''
    $TTL 300
    @ IN SOA localhost. root.localhost. 1 3600 900 604800 300
    @ IN NS  localhost.

    ; example.com   CNAME rpz-passthru.
    ; *.example.com CNAME rpz-passthru.
  '';
}
