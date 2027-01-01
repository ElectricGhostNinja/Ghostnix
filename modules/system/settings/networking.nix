# NetworkManager and the default host firewall.
{ ... }:
{
  flake.modules.nixos.networking = {
    networking.networkmanager.enable = true;
    networking.networkmanager.wifi.powersave = false;

    # Prefer 5 GHz Wi-Fi and avoid 2.4 GHz connections.
    networking.networkmanager.connectionConfig = {
      "802-11-wireless.band" = "a";
    };
  };
}
