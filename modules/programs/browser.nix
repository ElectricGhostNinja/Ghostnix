# Web browsing: one capability, two module classes.
{ ... }:
let
  browser = "firefox";
in {
  flake.modules.nixos.browser = {
    programs.${browser}.enable = true;
  };

  flake.modules.homeManager.browser = {
    programs.${browser}.enable = true;
  };
}
