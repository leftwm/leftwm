{ config, pkgs, ... }:
{
  system.stateVersion = "23.05";
  boot.initrd.availableKernelModules = [
    "virtio_net"
    "virtio_pci"
    "virtio_mmio"
    "virtio_blk"
    "virtio_scsi"
    "9p"
    "9pnet_virtio"
  ];
  boot.initrd.kernelModules = [
    "virtio_balloon"
    "virtio_console"
    "virtio_rng"
  ];

  virtualisation.diskImage = "./.nixos-vm/${config.system.name}.qcow2";
  virtualisation.qemu.options = [
    "-vga virtio"
    "-display gtk,gl=on"
  ];

  users.users.leftwm = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "video"
      "render"
      "input"
    ];
    initialPassword = "";
    home = "/home/leftwm";
  };

  networking = {
    hostName = "leftwm";
    networkmanager.enable = true;
  };

  environment.systemPackages = with pkgs; [
    alacritty
    foot # lightweight wayland terminal as fallback
    cage # minimal wayland kiosk compositor, useful for testing
    weston # reference compositor, good sanity check
    wayland-utils # wayland-info etc.
    drm_info # inspect DRM/KMS devices
    usbutils
    pciutils
  ];

  # Enable DRM/KMS
  boot.kernelParams = [ "drm.debug=0" ];
  # hardware.opengl = {
  #   enable = true;
  #   driSupport = true;
  # };

  programs.git.enable = true;

  # Drop to TTY autologin, no display manager
  services.getty.autologinUser = "leftwm";

  services.openssh.enable = true;
  services.spice-vdagentd.enable = true;
  services.qemuGuest.enable = true;

  # Disable X entirely
  services.xserver.enable = false;
}
