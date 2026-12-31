# KDE Plasma 6. Switch: `ghost.desktop.plasma.enable`.
{ ... }:
{
  flake.modules.nixos.kde-plasma = { config, lib, pkgs, ... }: {
    options.ghost.desktop.plasma.enable = lib.mkEnableOption "the KDE Plasma desktop";

    config = lib.mkIf config.ghost.desktop.plasma.enable {
      # Plasma ships Kate (and KWrite) unless excluded.
      environment.plasma6.excludePackages = [ pkgs.kdePackages.kate ];
      services.desktopManager.plasma6.enable = true;
    };
  };
}
