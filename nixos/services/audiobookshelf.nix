{ ... }:

{
  services.audiobookshelf = {
    enable = true;
    host = "0.0.0.0";
    port = 13378;
    # The group used by the Samba shares, so both can manage the files
    group = "subspace";
    openFirewall = true;
  };

  # Wait for the ironwolf pool to be mounted
  systemd.services.audiobookshelf.after = [ "zfs.target" ];
}
