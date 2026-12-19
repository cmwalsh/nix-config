{ lib, ... }:

{
  # Kernel
  boot = {
    initrd.availableKernelModules = [
      "xhci_pci"
      "ahci"
      "nvme"
      "thunderbolt"
      "usb_storage"
      "usbhid"
      "sd_mod"
    ];

    kernelModules = [
      "kvm-amd"
    ];
  };

  hardware = {
    enableRedistributableFirmware = true;
    cpu.amd.updateMicrocode = lib.mkDefault true;
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  services.power-profiles-daemon.enable = true;

  # Firmware updates
  # https://nixos.wiki/wiki/Fwupd
  services = {
    fwupd.enable = true;
    smartd.enable = true;
  };
}
