{ pkgs, ... }:

{
  imports = [
    ./disk.nix
    ./hardware.nix

    ../../nixos/common
    ../../nixos/common/sops.nix

    ../../nixos/services/ssh.nix
  ];

  # Bootloader
  boot = {
    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };

    supportedFilesystems = [
      "zfs"
    ];

    zfs = {
      devNodes = "/dev/disk/by-id";
      extraPools = [ "ironwolf" ];
    };
  };

  # ZFS Scrub
  services.zfs.autoScrub.enable = true;

  # Zram
  zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 25;
  };

  # Networking
  networking = {
    hostName = "serenity";
    hostId = "1c33f6bb";

    networkmanager = {
      enable = true;

      ensureProfiles = {
        profiles.lan = {
          connection = {
            id = "lan";
            type = "ethernet";
            autoconnect = true;
          };

          ethernet = {
            mac-address = "38:05:25:3a:78:70";
          };

          ipv4 = {
            method = "manual";
            addresses = "192.168.3.5/24";
            gateway = "192.168.3.1";
            dns = "192.168.3.1;";
          };

          ipv6 = {
            method = "disabled";
          };
        };
      };
    };
  };

  # Users
  users.users.sysadmin = {
    isNormalUser = true;
    description = "System Administrator";
    extraGroups = [ "wheel" ];
    shell = pkgs.fish;

    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEN0kjP54K7ilxoulatCxPZBjNxLil01ACy1fn3p6yZy craig@defiant"
    ];
  };

  # Fish shell
  programs.fish = {
    enable = true;
    shellInit = "echo \"\" \n figurine -f \"3d.flf\" serenity; echo \"\"";
  };

  # System packages
  environment.systemPackages = with pkgs; [
    amdgpu_top
    radeontop
    btop
    lm_sensors
  ];

  # System programs
  programs = {
    nix-ld.enable = true;
  };
}
