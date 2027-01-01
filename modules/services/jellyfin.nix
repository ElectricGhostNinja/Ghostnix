# Media server: Jellyfin, with its web UI and LAN discovery ports open.
# Ports 8096/8920 (TCP) and 1900/7359 (UDP) are opened by `openFirewall`.
{ ... }:
{
  flake.modules.nixos.jellyfin = {
    services.jellyfin = {
      enable = true;
      openFirewall = true;

      # VAAPI hardware transcoding (AMD RX 9070 XT, renderD128).
      hardwareAcceleration = {
        enable = true;
        type = "vaapi";
        device = "/dev/dri/renderD128";
      };
    };

    # Ensure the external media drive is mounted before Jellyfin starts/scans.
    systemd.services.jellyfin.unitConfig.RequiresMountsFor = [ "/mnt/Media-2" ];
  };
}
