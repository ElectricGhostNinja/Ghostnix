{ inputs, ... }:
{
  flake.modules.nixos.openbattlenet = { pkgs, ... }: {
    environment.systemPackages = [
      inputs.openbnet.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
}
