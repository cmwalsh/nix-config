{ ... }:

{
  services.glance = {
    enable = true;
    openFirewall = true;

    settings = {
      server = {
        host = "0.0.0.0";
        port = 8080;
        proxied = true;
      };

      pages = [
        {
          name = "Home";
          width = "slim";
          center-vertically = true;
          columns = [
            {
              size = "full";
              widgets = [
                {
                  type = "search";
                  search-engine = "https://kagi.com/search?q={QUERY}";
                  placeholder = "Search Kagi...";
                  autofocus = true;
                }
                {
                  type = "monitor";
                  title = "Services";
                  cache = "1m";
                  sites = [
                    {
                      title = "Home Assistant";
                      url = "https://ha.sbsp.uk";
                      icon = "di:home-assistant";
                    }
                    {
                      title = "Immich";
                      url = "https://photos.sbsp.uk";
                      icon = "di:immich";
                    }
                    {
                      title = "NetBird";
                      url = "https://netbird.sbsp.uk";
                      icon = "di:netbird";
                    }
                    {
                      title = "Jellyfin";
                      url = "https://media.sbsp.uk";
                      icon = "di:jellyfin";
                    }
                    {
                      title = "Navidrome";
                      url = "https://music.sbsp.uk";
                      icon = "di:navidrome";
                    }
                    {
                      title = "Mealie";
                      url = "https://mealie.sbsp.uk";
                      icon = "di:mealie";
                    }
                    # {
                    #   title = "Forgejo";
                    #   url = "https://code.sbsp.uk";
                    #   icon = "di:forgejo";
                    # }
                  ];
                }
              ];
            }
          ];
        }

        {
          name = "Feeds";
          columns = [
            {
              size = "small";
              widgets = [
                {
                  type = "weather";
                  units = "metric";
                  hour-format = "12h";
                  location = "London, United Kingdom";
                }
                {
                  type = "clock";
                  hour-format = "24h";
                }
                {
                  type = "calendar";
                  first-day-of-week = "monday";
                }
              ];
            }
            {
              size = "full";
              widgets = [
                {
                  type = "rss";
                  title = "News";
                  style = "detailed-list";
                  limit = 30;
                  collapse-after = 10;
                  cache = "1h";
                  feeds = [
                    {
                      title = "NixOS";
                      url = "https://nixos.org/blog/announcements-rss.xml";
                      limit = 10;
                    }
                    {
                      title = "Linux Unplugged";
                      url = "https://linuxunplugged.com/rss";
                      limit = 10;
                    }
                    {
                      title = "Linux Matters";
                      url = "https://linuxmatters.sh/episode/index.xml";
                      limit = 10;
                    }
                    {
                      title = "2.5 Admins";
                      url = "https://2.5admins.com/feed/podcast";
                      limit = 10;
                    }
                    {
                      title = "Darknet Diaries";
                      url = "https://podcast.darknetdiaries.com/";
                      limit = 10;
                    }
                  ];
                }
              ];
            }
            {
              size = "small";
              widgets = [
                {
                  type = "markets";
                  title = "Crypto";
                  markets = [
                    {
                      symbol = "BTC-GBP";
                      name = "Bitcoin";
                    }
                    {
                      symbol = "ETH-GBP";
                      name = "Ethereum";
                    }
                  ];
                }
                {
                  type = "markets";
                  title = "Stocks";
                  markets = [
                    {
                      symbol = "AAPL";
                      name = "Apple";
                    }
                    {
                      symbol = "MSFT";
                      name = "Microsoft";
                    }
                    {
                      symbol = "NVDA";
                      name = "NVIDIA";
                    }
                  ];
                }
              ];
            }
          ];
        }
      ];
    };
  };
}
