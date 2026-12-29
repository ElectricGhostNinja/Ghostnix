{
  flake.modules.nixos.superfile = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.superfile ];
  };
}
