# Gaming: AMD graphics (RX 9070 XT), Steam, Heroic and helpers.
{ ... }:
{
  flake.modules.nixos.gaming = { pkgs, ... }: {
    # GPU: amdgpu kernel driver plus Mesa (RADV Vulkan), with 32-bit for games.
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };
    hardware.amdgpu.initrd.enable = true;
    hardware.enableRedistributableFirmware = true; # GPU firmware and CPU microcode

    programs.steam = {
      enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
      protontricks.enable = true;
    };
    programs.gamemode.enable = true;
    programs.gamescope.enable = true;
    users.users.ghost.extraGroups = [ "gamemode" ];

    environment.systemPackages = with pkgs; [
      heroic
      protonplus
      mangohud
      vulkan-tools # vulkaninfo, to check the driver
    ];
  };
}
