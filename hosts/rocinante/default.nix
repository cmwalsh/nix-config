{ pkgs, ... }:

{
  imports = [
    ./hardware.nix
    ./disk.nix
    ./netbird.nix

    ../../nixos/common
    ../../nixos/common/sops.nix

    ../../nixos/router/network.nix
    ../../nixos/router/dhcp.nix
    ../../nixos/router/dns.nix
    ../../nixos/router/firewall.nix

    ../../nixos/services/ssh.nix
  ];

  # Bootloader
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };

    # Packet forwarding
    kernel.sysctl = {
      "net.ipv4.ip_forward" = true;
      "net.ipv6.conf.all.forwarding" = true;
      "net.ipv6.conf.default.forwarding" = true;
    };

    supportedFilesystems = [ "btrfs" ];
  };

  # Zram
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 25;
  };

  # Network
  networking = {
    hostId = "a47e9892";
    hostName = "rocinante";
    useNetworkd = true;
    useDHCP = false;
    firewall.enable = false;
    enableIPv6 = false;
  };

  # System packages
  environment.systemPackages = with pkgs; [
    tcpdump
    ethtool
    iperf3
    bind
    ppp
  ];

  # Users
  users.users.sysadmin = {
    isNormalUser = true;
    description = "System Administrator";
    shell = pkgs.fish;

    extraGroups = [
      "wheel"
    ];

    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEN0kjP54K7ilxoulatCxPZBjNxLil01ACy1fn3p6yZy craig@defiant"
    ];
  };

  # Fish shell
  programs.fish = {
    enable = true;
    shellInit = "echo \"\" \n figurine -f \"3d.flf\" rocinante; echo \"\"";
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
  sops.secrets.netbird-setup-key = {
    key = "netbird_setup_key_server";
  };
}
