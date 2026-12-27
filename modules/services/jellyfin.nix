# Media server: Jellyfin, with its web UI and LAN discovery ports open.
# Ports 8096/8920 (TCP) and 1900/7359 (UDP) are opened by `openFirewall`.
{ ... }:
{
  flake.modules.nixos.jellyfin = {
    services.jellyfin = {
      enable = true;
      openFirewall = true;

      # Optional VAAPI hardware transcoding on AMD/Intel iGPUs:
      # hardwareAcceleration = {
      #   enable = true;
      #   type = "vaapi";
      #   device = "/dev/dri/renderD128";
      # };
    };
  };
}
