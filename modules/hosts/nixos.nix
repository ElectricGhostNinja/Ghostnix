# Host aspect: a thin composition of features. Nothing else in the repo needs
# to change when adding or removing a feature.
{ inputs, ... }:
{
  flake.modules.nixos.nixos = {
    imports = [
      inputs.self.modules.nixos.hardware-ghost
      inputs.self.modules.nixos.disko-ghost
      inputs.self.modules.nixos.system-desktop
      inputs.self.modules.nixos.ghost
    ];

    # Desktop switches: true = on, false = off. Rebuild to apply.
    ghost.desktop = {
      plasma.enable = true;
      cosmic.enable = true;
      umbriel.enable = true;
    };

    networking.hostName = "nixos";
    system.stateVersion = "26.11";
  };

  flake.nixosConfigurations = inputs.self.lib.mkNixos "x86_64-linux" "nixos";
  flake.checks."x86_64-linux"."ghostnix:nixos" =
    inputs.self.nixosConfigurations.nixos.config.system.build.toplevel;
}
