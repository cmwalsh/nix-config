{ config, pkgs-unstable, ... }:

{
  sops.secrets.netbird-setup-key = {
    sopsFile = ../../secrets/shared.yaml;
    key = "netbird_setup_key_server";
  };

  services.netbird = {
    enable = true;
    package = pkgs-unstable.netbird;
    ui.enable = false;
    useRoutingFeatures = "both";

    clients.default = {
      environment = {
        NB_MANAGEMENT_URL = "https://netbird.sbsp.uk";
      };

      login = {
        enable = true;
        setupKeyFile = config.sops.secrets.netbird-setup-key.path;

        systemdDependencies = [
          "sops-install-secrets.service"
          "podman-netbird-server.service"
          "nginx.service"
        ];
      };
    };
  };
}
