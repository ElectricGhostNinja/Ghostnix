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

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
    hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  };
}
