# Persistent mount points for the USB external drives.
# On NixOS /etc/fstab is a read-only symlink into /nix/store, so these must be
# declared here rather than edited via GNOME Disks / fstab directly.
# x-systemd.automount mounts on first access, and nofail keeps boot working
# when a drive is unplugged.
{ ... }:
{
  flake.modules.nixos.external-drives = {
    fileSystems = {
      "/mnt/Media-2" = {
        device = "/dev/disk/by-uuid/c337f66e-a46b-491b-b44d-1e5012a15b0b";
        fsType = "ext4";
        options = [
          "nofail"
          "x-systemd.automount"
          "x-systemd.device-timeout=10s"
          "x-systemd.idle-timeout=0"
        ];
      };

      "/mnt/Steam-Games" = {
        device = "/dev/disk/by-uuid/a431e0ab-1dbd-4d25-bc2c-b23ecb058b64";
        fsType = "ext4";
        options = [
          "nofail"
          "x-systemd.automount"
          "x-systemd.device-timeout=10s"
          "x-systemd.idle-timeout=0"
        ];
      };

      "/mnt/USB-FD" = {
        device = "/dev/disk/by-uuid/cb6b748f-b096-4321-bf1b-f121b82e23b9";
        fsType = "f2fs";
        options = [
          "nofail"
          "x-systemd.automount"
          "x-systemd.device-timeout=10s"
          "x-systemd.idle-timeout=0"
        ];
      };
    };
  };
}
