# KDE Plasma 6 session on X11 with SDDM.
{ ... }:
{
  flake.modules.nixos.kde-plasma = { pkgs, ... }: {
    # Plasma ships Kate (and KWrite) unless excluded.
    environment.plasma6.excludePackages = [ pkgs.kdePackages.kate ];

    services = {
      xserver.enable = true;
      displayManager.sddm.enable = true;
      desktopManager.plasma6.enable = true;
    };
  };
}
