{ pkgs, ... }:

{
  imports = [
    ./disk.nix
    # ./netbird.nix

    ../../nixos/common
    ../../nixos/common/sops.nix

    ../../nixos/services/ssh.nix
    ../../nixos/services/podman.nix
    # ../../nixos/services/acme.nix
    # ../../nixos/services/nginx.nix

    # ../../nixos/containers/netbird.nix
  ];

  # Boot configuration
  boot = {
    initrd.availableKernelModules = [
      "virtio_pci"
      "virtio_scsi"
      "virtio_blk"
      "sd_mod"
      "ahci"
    ];

    kernelModules = [ "wireguard" ];

    kernel.sysctl = {
      "net.ipv4.ip_forward" = 1;
      "net.ipv6.conf.all.forwarding" = 1;
    };

    loader.grub = {
      enable = true;
      efiSupport = true;
      efiInstallAsRemovable = true;
    };
  };

  # Networking
  networking = {
    hostName = "citadel";
    useDHCP = true;

    firewall = {
      enable = true;

      allowedTCPPorts = [
        80 # HTTP
        443 # HTTPS
      ];

      allowedUDPPorts = [
        3478 # STUN
        51821 # NetBird client WireGuard
      ];
    };
  };

  # SSH
  services.openssh = {
    enable = true;

    settings = {
      PermitRootLogin = "prohibit-password";
      PasswordAuthentication = false;
    };
  };

  # Users
  users.users = {
    root.openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEN0kjP54K7ilxoulatCxPZBjNxLil01ACy1fn3p6yZy craig@defiant"
    ];

    sysadmin = {
      isNormalUser = true;
      extraGroups = [ "wheel" ];
      shell = pkgs.fish;

      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEN0kjP54K7ilxoulatCxPZBjNxLil01ACy1fn3p6yZy craig@defiant"
      ];
    };
  };

  # Fish shell
  programs.fish = {
    enable = true;
    shellInit = "echo \"\" \n figurine -f \"3d.flf\" citadel; echo \"\"";
  };

  # System programs
  programs = {
    nix-ld.enable = true;

    direnv = {
      enable = true;
      nix-direnv.enable = true;
      silent = true;
    };
  };

  # Secrets
  # sops.secrets.netbird-setup-key = {
  #   key = "netbird_setup_key_server";
  # };
}
