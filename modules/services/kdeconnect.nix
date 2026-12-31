# KDE Connect: link your phone. Opens TCP/UDP ports 1714-1764.
{ ... }:
{
  flake.modules.nixos.kdeconnect = {
    programs.kdeconnect.enable = true;
  };
}
