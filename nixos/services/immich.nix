{ pkgs-unstable, ... }:

{
  services.immich = {
    enable = true;
    package = pkgs-unstable.immich;
    host = "0.0.0.0";
    openFirewall = true;

    # This is a dedicated Immich-specific directory
    mediaLocation = "/ironwolf/media/photos/immich";

    # Radeon 890M for transcode + machine-learning (smart search, faces).
    accelerationDevices = [ "/dev/dri/renderD128" ];
  };
}
