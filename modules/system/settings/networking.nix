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

    # Stop rtw89 PCIe ASPM ring stalls and AMD-Vi DMA page faults.
    boot.extraModprobeConfig = ''
      options rtw89_pci disable_aspm_l1=1 disable_aspm_l1ss=1 disable_clkreq=1
      options rtw89_core disable_ps_mode=1
    '';
    # pcie_aspm=off overrides BIOS-enabled ASPM L1 on the Wi-Fi link.
    boot.kernelParams = [ "iommu=pt" "pcie_aspm=off" ];
  };
}
