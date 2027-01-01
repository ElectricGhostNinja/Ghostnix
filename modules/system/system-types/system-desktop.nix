# Desktop system type: inherits system-cli and composes the desktop features.
{ inputs, ... }:
{
  flake.modules.nixos.system-desktop = {
    imports = [
      inputs.self.modules.nixos.system-cli
      inputs.self.modules.nixos.external-drives
      inputs.self.modules.nixos.login
      inputs.self.modules.nixos.kde-plasma
      inputs.self.modules.nixos.cosmic
      inputs.self.modules.nixos.umbriel
      inputs.self.modules.nixos.lact
      inputs.self.modules.nixos.audio
      inputs.self.modules.nixos.printing
      inputs.self.modules.nixos.jellyfin
      inputs.self.modules.nixos.browser
      inputs.self.modules.nixos.thorium
      inputs.self.modules.nixos.ladybird
      inputs.self.modules.nixos.neomacs
      inputs.self.modules.nixos.gnome-disk-utility
      inputs.self.modules.nixos.ghost-tools
      inputs.self.modules.nixos.gaming
      inputs.self.modules.nixos.lazygit
      inputs.self.modules.nixos.nix-ld
      inputs.self.modules.nixos.wowup
      inputs.self.modules.nixos.openbattlenet
      inputs.self.modules.nixos.vesktop
      inputs.self.modules.nixos.superfile
      inputs.self.modules.nixos.kdeconnect
      inputs.self.modules.nixos.input-remapper
      inputs.self.modules.nixos.antimicrox
      inputs.self.modules.nixos.flydigi
    ];
  };
}
