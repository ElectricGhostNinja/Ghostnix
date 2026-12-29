# Gaming: Steam, Heroic and helpers. Pulls in the AMD GPU aspect.
{ inputs, ... }:
{
  flake.modules.nixos.gaming = { pkgs, ... }: {
    imports = [ inputs.self.modules.nixos.amd-gpu ];

    programs.steam = {
      enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
      protontricks.enable = true;
    };
    programs.gamemode.enable = true;
    programs.gamescope.enable = true;

    environment.systemPackages = with pkgs; [
      heroic
      protonplus
      mangohud
    ];
  };
}
