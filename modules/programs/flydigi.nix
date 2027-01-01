# Flydigi Vader 3 Pro: padctl daemon for paddles/extra buttons on Linux.
{ inputs, ... }:
{
  flake.modules.nixos.flydigi = { pkgs, ... }:
    let
      padctl = inputs.padctl.packages.${pkgs.stdenv.hostPlatform.system}.default;
    in
    {
      environment.systemPackages = [ padctl ];

      # uinput is required for padctl's virtual gamepad output.
      hardware.uinput.enable = true;

      # Tag padctl's virtual IMU node as an accelerometer (not a joystick).
      services.udev.extraRules = ''
        SUBSYSTEM=="input", ATTRS{uniq}=="padctl/*", ATTRS{name}=="*IMU*", \
          ENV{ID_INPUT_ACCELEROMETER}="1", ENV{ID_INPUT_JOYSTICK}=""
      '';

      # User service: runs padctl against device configs in ~/.config/padctl/devices
      # (or /etc/padctl/devices). Place your device TOML there, e.g.:
      #   ~/.config/padctl/devices/vader3-pro-dinput.toml
      systemd.user.services.padctl = {
        description = "padctl HID gamepad remapper";
        after = [ "default.target" ];
        wantedBy = [ "default.target" ];
        serviceConfig = {
          ExecStart = "${padctl}/bin/padctl --config-dir %h/.config/padctl/devices";
          Restart = "on-failure";
          RestartSec = 2;
        };
      };
    };
}
