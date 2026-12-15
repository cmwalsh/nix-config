{ config, pkgs-unstable, ... }:

{
  sops.secrets.netbird-setup-key = {
    sopsFile = ../../secrets/shared.yaml;
    key = "netbird_setup_key_workstation";
  };

  services.netbird = {
    enable = true;
    package = pkgs-unstable.netbird;
    useRoutingFeatures = "client";

    ui = {
      enable = true;
      package = pkgs-unstable.netbird-ui;
    };

    clients.default = {
      environment = {
        NB_MANAGEMENT_URL = "https://netbird.sbsp.uk";
      };

      login = {
        enable = true;
        setupKeyFile = config.sops.secrets.netbird-setup-key.path;
        systemdDependencies = [ "sops-install-secrets.service" ];
      };
    };
  };

  # Needed for NetBird's DNS names to work.
  services.resolved.enable = true;
}
