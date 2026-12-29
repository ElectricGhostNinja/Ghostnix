# Optional SSH feature: demonstrates one file contributing to multiple classes.
# Not enabled on the host by default — add `inputs.self.modules.nixos.ssh` to
# modules/hosts/nixos.nix (and the homeManager aspect to users/ghost.nix) to use.
# Optional SSH feature: demonstrates one file contributing to multiple classes.
# Not enabled on the host by default — add `inputs.self.modules.nixos.ssh` to
# modules/hosts/nixos.nix (and the homeManager aspect to users/ghost.nix) to use.
{ ... }:
let
  sshPort = 22;
in {
  flake.modules.nixos.ssh = {
    services.openssh = {
      enable = true;
      ports = [ sshPort ];
      settings.PasswordAuthentication = false;
    };
    networking.firewall.allowedTCPPorts = [ sshPort ];
  };

  flake.modules.homeManager.ssh = {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;
    };
  };
}
