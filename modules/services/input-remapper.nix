# input-remapper: remap keyboard, mouse and gamepad buttons.
{ ... }:
{
  flake.modules.nixos.input-remapper = {
    services.input-remapper.enable = true;
  };
}
