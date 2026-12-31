# Login screen. SDDM stays on whichever desktops are switched on,
# and lists each of them in its session chooser.
{ ... }:
{
  flake.modules.nixos.login = { config, ... }: {
    services.xserver.enable = true;
    services.displayManager.sddm.enable = true;

    assertions = [{
      assertion = with config.ghost.desktop; plasma.enable || cosmic.enable || umbriel.enable;
      message = "Turn on at least one desktop in modules/hosts/nixos.nix.";
    }];
  };
}
