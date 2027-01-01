{ ... }:
{
  flake.modules.nixos.jellyfin = { pkgs, ... }: {
    services.jellyfin = {
      enable = true;
      openFirewall = true; # LAN access, web UI on 8096
    };

    # GPU access for transcoding
    hardware.graphics.enable = true;
    users.users.jellyfin.extraGroups = [ "render" "video" ];

    environment.systemPackages = [ pkgs.libva-utils ]; # provides vainfo
  };
}
