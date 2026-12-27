# Framework boilerplate: enable flake-parts' `flake.modules` option registry,
# declare supported systems, and provide a helper to build a NixOS configuration
# from a host aspect.
{ inputs, lib, ... }:
let
  # Turn `flake.modules.nixos.<name>` into `flake.nixosConfigurations.<name>`.
  mkNixos = system: name: {
    ${name} = inputs.nixpkgs.lib.nixosSystem {
      modules = [
        inputs.self.modules.nixos.${name}
        { nixpkgs.hostPlatform = lib.mkDefault system; }
      ];
    };
  };
in
{
  imports = [
    inputs.flake-parts.flakeModules.modules
  ];

  systems = [
    "x86_64-linux"
  ];

  flake.lib = {
    inherit mkNixos;
  };
}
