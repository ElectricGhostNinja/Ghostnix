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
      environment.etc."padctl/devices/vader3-pro-dinput.toml".source =
        ./flydigi/vader3-pro-dinput.toml;

      # Tag padctl's virtual IMU node as an accelerometer (not a joystick).
      # Grant the active session user access to the Flydigi hidraw device.
      services.udev.extraRules = ''
        SUBSYSTEM=="input", ATTRS{uniq}=="padctl/*", ATTRS{name}=="*IMU*", 
          ENV{ID_INPUT_ACCELEROMETER}="1", ENV{ID_INPUT_JOYSTICK}=""
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="04b4", ATTRS{idProduct}=="2412", TAG+="uaccess"
      '';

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
