# COSMIC desktop. Switch: `ghost.desktop.cosmic.enable`.
{ ... }:
{
  flake.modules.nixos.cosmic = { config, lib, ... }: {
    options.ghost.desktop.cosmic.enable = lib.mkEnableOption "the COSMIC desktop";

    config = lib.mkIf config.ghost.desktop.cosmic.enable {
      services.desktopManager.cosmic.enable = true;
      security.pam.services.sddm.enableGnomeKeyring = true;

      # COSMIC defaults Qt apps to qt5ct in every session, which would also
      # restyle Plasma. Leave Qt theming alone while Plasma is on.
      qt.platformTheme = lib.mkIf config.ghost.desktop.plasma.enable null;
    };
  };
}
