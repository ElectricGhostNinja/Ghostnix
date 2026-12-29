{
  flake.modules.nixos.vesktop = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.vesktop ];
  };
}
