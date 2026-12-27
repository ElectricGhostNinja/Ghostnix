# System-wide CLI, media, and gaming packages for the Ghostnix desktop.
{ ... }:
{
  flake.modules.nixos.ghost-tools = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      wget
      iw
      opencode
      fzf
      jq
      qbittorrent
      fastfetch
      nomacs
      micro
    ];
  };
}
