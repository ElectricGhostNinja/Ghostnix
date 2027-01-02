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

      # Device config (declarative). padctl reads *.toml from this directory.
      # mode makes NixOS copy the file: padctl skips symlinks in this folder.
      environment.etc."padctl/devices/vader3-pro-dinput.toml" = {
        source = ./flydigi/vader3-pro-dinput.toml;
        mode = "0444";
      };

      # C and Z go out as keyboard keys, because they sit outside the Elite 2's
      # four paddles. Change the keys here to whatever you want to bind.
      environment.etc."padctl/mappings/vader3.toml".text = ''
        name = "vader3"

        [remap]
        C = "KEY_F7"
        Z = "KEY_F8"
        # Tap / hold / double press on one button, for example:
        # M1 = { tap = "KEY_1", hold = "KEY_2", double = "KEY_3" }
      '';

      # Apply that mapping automatically when the controller connects.
      environment.etc."padctl/config.toml".text = ''
        version = 1

        [[device]]
        name = "Flydigi Vader 3 Pro (DInput/2.4G)"
        default_mapping = "vader3"
      '';

      # Tag padctl's virtual IMU node as an accelerometer (not a joystick).
      # Grant the active session user access to the Flydigi hidraw device.
      services.udev.packages = [
        (pkgs.writeTextDir "lib/udev/rules.d/70-padctl.rules" ''
        SUBSYSTEM=="input", ATTRS{uniq}=="padctl/*", ATTRS{name}=="*IMU*", ENV{ID_INPUT_ACCELEROMETER}="1", ENV{ID_INPUT_JOYSTICK}=""
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="04b4", ATTRS{idProduct}=="2412", TAG+="uaccess"
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3554", ATTRS{idProduct}=="fa09", TAG+="uaccess"
      '')
      ];

      # User service: runs padctl against the declarative device config.
      systemd.user.services.padctl = {
        description = "padctl HID gamepad remapper";
        after = [ "default.target" ];
        wantedBy = [ "default.target" ];
        serviceConfig = {
          ExecStart = "${padctl}/bin/padctl --config-dir /etc/padctl/devices";
          Restart = "on-failure";
          RestartSec = 2;
        };
      };
    };
}
