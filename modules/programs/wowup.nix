{
  flake.modules.nixos.wowup = { pkgs, ... }: {
    environment.systemPackages = [ pkgs.wowup-cf ];
  };
}
