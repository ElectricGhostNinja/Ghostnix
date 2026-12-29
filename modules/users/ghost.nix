# Everything about the ghost user: system account and Home Manager environment.
# A host gets this user by importing `modules.nixos.ghost`.
{ inputs, ... }:
{
  flake.modules.nixos.ghost = { pkgs, ... }: {
    imports = [
      inputs.self.modules.nixos.home-manager
      inputs.self.modules.nixos.shell
    ];

    # Set the password with `passwd ghost` after switching.
    users.users.ghost = {
      isNormalUser = true;
      description = "Ghost Ninja";
      extraGroups = [ "networkmanager" "wheel" "gamemode" ];
      shell = pkgs.zsh;
    };

    home-manager.users.ghost = inputs.self.modules.homeManager.ghost;
  };

  flake.modules.homeManager.ghost = {
    imports = [
      inputs.self.modules.homeManager.shell
      inputs.self.modules.homeManager.browser
      inputs.self.modules.homeManager.neomacs
      inputs.self.modules.homeManager.mega
      inputs.self.modules.homeManager.ssh
    ];

    home = {
      username = "ghost";
      homeDirectory = "/home/ghost";
      stateVersion = "26.11";
    };

    programs.git = {
      enable = true;
      settings.user.name = "Ghost Ninja";
      settings.user.email = "electricghostninja@gmail.com";
    };
  };
}
