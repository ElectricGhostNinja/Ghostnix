# Base system type: everything a headless NixOS machine needs.
# Hosts inherit this through their system-desktop aspect.
{ inputs, ... }:
{
  flake.modules.nixos.system-cli = {
    imports = [
      inputs.self.modules.nixos.nix-settings
      inputs.self.modules.nixos.boot
      inputs.self.modules.nixos.locale
      inputs.self.modules.nixos.networking
    ];
  };
}
