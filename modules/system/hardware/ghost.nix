# Hardware scan for the Ghostnix desktop (btrfs on NVMe, systemd-boot).
# Generated values from nixos-generate-config, kept as a flake-parts module
# so every file in modules/ has the same semantic meaning.
{ ... }:
{
  flake.modules.nixos.hardware-ghost = { config, lib, modulesPath, ... }: {
    imports = [
      (modulesPath + "/installer/scan/not-detected.nix")
    ];

    boot.initrd.availableKernelModules = [
      "nvme" "xhci_pci_prom21" "ahci" "xhci_pci" "thunderbolt" "uas"
      "usbhid" "usb_storage" "sd_mod"
    ];
    boot.initrd.kernelModules = [ ];
    boot.kernelModules = [ "kvm-amd" ];
    boot.extraModulePackages = [ ];

    fileSystems."/" = {
      device = "/dev/disk/by-uuid/24333bb5-9383-4a0d-83a9-b3da89325513";
      fsType = "btrfs";
    };

    fileSystems."/home" = {
      device = "/dev/disk/by-uuid/24333bb5-9383-4a0d-83a9-b3da89325513";
      fsType = "btrfs";
      options = [ "subvol=home" ];
    };

    fileSystems."/nix" = {
      device = "/dev/disk/by-uuid/24333bb5-9383-4a0d-83a9-b3da89325513";
      fsType = "btrfs";
      options = [ "subvol=nix" ];
    };

    fileSystems."/boot" = {
      device = "/dev/disk/by-uuid/1681-7E00";
      fsType = "vfat";
      options = [ "fmask=0077" "dmask=0077" ];
    };

    swapDevices = [
      { device = "/dev/disk/by-uuid/25604a86-0b5d-422b-b1a2-d9381ee022d1"; }
    ];

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
    hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  };
}
