# AntiMicroX: map gamepad controls to keyboard and mouse.
{ ... }:
{
  flake.modules.nixos.antimicrox = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.antimicrox ];

    # Lets the logged-in user send input through uinput (needed on Wayland).
    hardware.uinput.enable = true;
    services.udev.packages = [ pkgs.antimicrox ];
  };
}
