{ ... }:

{
  services.nginx = {
    enable = true;
    recommendedOptimisation = true;
    recommendedTlsSettings = true;
    recommendedProxySettings = true;

    virtualHosts = {
      # Netbird Server
      "netbird.sbsp.uk" = {
        useACMEHost = "sbsp.uk";
        forceSSL = true;

        # NetBird clients keep connections open for a long time.
        extraConfig = ''
          client_header_timeout 1d;
          client_body_timeout 1d;
        '';

        # Web interface.
        locations."/" = {
          proxyPass = "http://127.0.0.1:8080";
        };

        # API and login.
        locations."/api/" = {
          proxyPass = "http://127.0.0.1:8081";
        };

        locations."/oauth2/" = {
          proxyPass = "http://127.0.0.1:8081";
        };

        # WebSocket connections.
        locations."/relay" = {
          proxyPass = "http://127.0.0.1:8081";
          proxyWebsockets = true;

          extraConfig = ''
            proxy_read_timeout 1d;
            proxy_send_timeout 1d;
          '';
        };

        locations."/ws-proxy/" = {
          proxyPass = "http://127.0.0.1:8081";
          proxyWebsockets = true;

          extraConfig = ''
            proxy_read_timeout 1d;
            proxy_send_timeout 1d;
          '';
        };

        # gRPC connections from NetBird clients.
        locations."/signalexchange.SignalExchange/" = {
          extraConfig = ''
            grpc_pass grpc://127.0.0.1:8081;
            grpc_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            grpc_read_timeout 1d;
            grpc_send_timeout 1d;
            grpc_socket_keepalive on;
            client_max_body_size 0;
          '';
        };

        locations."/management.ManagementService/" = {
          extraConfig = ''
            grpc_pass grpc://127.0.0.1:8081;
            grpc_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            grpc_read_timeout 1d;
            grpc_send_timeout 1d;
            grpc_socket_keepalive on;
            client_max_body_size 0;
          '';
        };
      };

      # Home Assistant
      "ha.sbsp.uk" = {
        useACMEHost = "sbsp.uk";
        forceSSL = true;

        locations."/" = {
          proxyPass = "http://100.110.184.78:8123";
          proxyWebsockets = true;
        };
      };

      # Immich
      "photos.sbsp.uk" = {
        useACMEHost = "sbsp.uk";
        forceSSL = true;

        locations."/" = {
          proxyPass = "http://100.110.190.101:2283";
          proxyWebsockets = true;

          # Allow large photo and video uploads.
          extraConfig = ''
            client_max_body_size 50000M;
            proxy_request_buffering off;
            proxy_read_timeout 600s;
            proxy_send_timeout 600s;
          '';
        };
      };

      # Jellyfin
      "media.sbsp.uk" = {
        useACMEHost = "sbsp.uk";
        forceSSL = true;

        locations."/" = {
          proxyPass = "http://100.110.190.101:8096";
          proxyWebsockets = true;
        };
      };

      # Navidrome
      "music.sbsp.uk" = {
        useACMEHost = "sbsp.uk";
        forceSSL = true;

        locations."/" = {
          proxyPass = "http://100.110.190.101:4533";
          proxyWebsockets = true;
        };
      };

      # Mealie
      "mealie.sbsp.uk" = {
        useACMEHost = "sbsp.uk";
        forceSSL = true;

        locations."/" = {
          proxyPass = "http://100.110.190.101:9000";
          proxyWebsockets = true;

          extraConfig = ''
            client_max_body_size 50M;
          '';
        };
      };

      "books.sbsp.uk" = {
        forceSSL = true;
        enableACME = true;

        locations."/" = {
          proxyPass = "http://100.110.190.101:13378";
          proxyWebsockets = true;
          recommendedProxySettings = true;

          extraConfig = ''
            # Allow whole audiobooks to be uploaded through the browser
            client_max_body_size 10g;
            proxy_request_buffering off;

            # Stream audio straight through instead of buffering it on citadel
            proxy_buffering off;
            proxy_read_timeout 300s;
          '';
        };
      };
    };
  };

  networking.firewall.allowedTCPPorts = [
    80
    443
  ];
}
