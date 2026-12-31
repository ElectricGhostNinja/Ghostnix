{ ... }:
{
  flake.modules.nixos.lact = {
    services.lact.enable = true;
    hardware.amdgpu.overdrive.enable = true;
  };
}
