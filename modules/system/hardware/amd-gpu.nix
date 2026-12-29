# AMD graphics (RX 9070 XT): amdgpu kernel driver plus Mesa (RADV Vulkan).
{ ... }:
{
  flake.modules.nixos.amd-gpu = { pkgs, ... }: {
    hardware.graphics = {
      enable = true;
      enable32Bit = true; # 32-bit games
    };
    hardware.amdgpu.initrd.enable = true;
    hardware.enableRedistributableFirmware = true; # GPU firmware and CPU microcode

    environment.systemPackages = [ pkgs.vulkan-tools ]; # vulkaninfo, to check the driver
  };
}
