# NetworkManager and the default host firewall.
{ ... }:
{
  flake.modules.nixos.networking = {
    networking.networkmanager.enable = true;
    networking.networkmanager.wifi.powersave = false;
  };
}
