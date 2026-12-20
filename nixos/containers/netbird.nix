{ config, ... }:

{
  sops = {
    secrets = {
      "netbird/auth_secret" = {
        sopsFile = ../../secrets/citadel.yaml;
      };

      "netbird/encryption_key" = {
        sopsFile = ../../secrets/citadel.yaml;
      };
    };

    templates = {
      "netbird-env" = {
        content = ''
          NB_AUTH_SECRET=${config.sops.placeholder."netbird/auth_secret"}
          NB_STORE_ENCRYPTION_KEY=${config.sops.placeholder."netbird/encryption_key"}
        '';

        restartUnits = [ "podman-netbird-server.service" ];
      };
    };
  };

  systemd.tmpfiles.rules = [
    "d /srv/netbird 0750 root root -"
    "d /srv/netbird/server 0750 root root -"
  ];

  virtualisation.oci-containers = {
    backend = "podman";

    # Management, signal, relay, STUN and login.
    containers.netbird-server = {
      image = "docker.io/netbirdio/netbird-server:latest";
      autoStart = true;

      ports = [
        "127.0.0.1:8081:80"
        "3478:3478/udp"
      ];

      volumes = [
        "/srv/netbird/server:/var/lib/netbird"
        "${../config/netbird.yaml}:/etc/netbird/config.yaml:ro"
      ];

      cmd = [
        "--config"
        "/etc/netbird/config.yaml"
      ];

      environmentFiles = [
        config.sops.templates."netbird-env".path
      ];

      labels = {
        "io.containers.autoupdate" = "registry";
      };
    };

    # Web interface.
    containers.netbird-dashboard = {
      image = "docker.io/netbirdio/dashboard:latest";
      autoStart = true;

      ports = [
        "127.0.0.1:8080:80"
      ];

      environment = {
        NETBIRD_MGMT_API_ENDPOINT = "https://netbird.sbsp.uk";
        NETBIRD_MGMT_GRPC_API_ENDPOINT = "https://netbird.sbsp.uk";
        AUTH_AUTHORITY = "https://netbird.sbsp.uk/oauth2";
        AUTH_CLIENT_ID = "netbird-dashboard";
        AUTH_AUDIENCE = "netbird-dashboard";
        USE_AUTH0 = "false";
        AUTH_SUPPORTED_SCOPES = "openid profile email groups";
        AUTH_REDIRECT_URI = "/nb-auth";
        AUTH_SILENT_REDIRECT_URI = "/nb-silent-auth";

        # HTTPS is handled outside the container.
        NGINX_SSL_PORT = "disabled";
      };

      labels = {
        "io.containers.autoupdate" = "registry";
      };
    };
  };

  # Ensure the sops-rendered secrets are available before NetBird starts.
  systemd.services."podman-netbird-server" = {
    after = [ "sops-install-secrets.service" ];
    wants = [ "sops-install-secrets.service" ];
  };

  # STUN, which clients reach directly.
  networking.firewall.allowedUDPPorts = [ 3478 ];
}
