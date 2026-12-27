# Disk management: GNOME Disks for inspecting, mounting, and formatting drives.
{ ... }:
{
  flake.modules.nixos.gnome-disk-utility = { pkgs, ... }: {
    environment.systemPackages = [
      pkgs.gnome-disk-utility
    ];
  };
}
