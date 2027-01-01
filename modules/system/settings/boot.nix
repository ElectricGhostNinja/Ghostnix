# Bootloader and kernel.
{ ... }:
{
  flake.modules.nixos.boot = { pkgs, ... }: {
    boot = {
      loader = {
        systemd-boot.enable = true;
        efi.canTouchEfiVariables = true;
      };
      kernelPackages = pkgs.linuxPackages_latest;

      # Crash diagnostics: capture traces on lockups/panics when possible.
      # (A total electrical freeze will still leave no trace.)
      kernelParams = [
        "nmi_watchdog=1"
      ];

      kernelModules = [ "efi_pstore" ];
      initrd.kernelModules = [ "efi_pstore" ];

      kernel.sysctl = {
        "kernel.hardlockup_panic" = 1;
        "kernel.hung_task_panic" = 1;
        "kernel.panic_on_oops" = 1;
        "kernel.panic" = 10;
        "kernel.softlockup_panic" = 0;
      };
    };

  };
}
