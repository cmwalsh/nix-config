{ pkgs, ... }:

{
  virtualisation.libvirtd = {
    enable = true;

    qemu = {
      package = pkgs.qemu_kvm;
      runAsRoot = false;
      swtpm.enable = true;
    };
  };

  environment.systemPackages = with pkgs; [
    virtiofsd
    virtio-win
    pciutils
    usbutils
  ];

  # VFIO udev rule
  services.udev.extraRules = ''
    SUBSYSTEM=="vfio", OWNER="root", GROUP="kvm", MODE="0660"
  '';
}
