# Make Home Manager part of the NixOS evaluation. Each user feature adds its own
# `home-manager.users.<name>`, so this file knows nothing about users.
{ inputs, ... }:
{
  flake.modules.nixos.home-manager = {
    imports = [
      inputs.home-manager.nixosModules.home-manager
    ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "bak";
    };
  };
}
