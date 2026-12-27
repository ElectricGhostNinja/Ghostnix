# YOUR DEFAULT APPS. Change them here and rebuild.
#   package: what gets installed
#   command: what the keybind runs
#   desktop: what opens links and files
{ inputs, ... }:
{
  flake.modules.nixos.default-apps = { config, lib, pkgs, ... }:
    let
      apps = config.ghost.apps;
      open = app: types: lib.genAttrs types (_: apps.${app}.desktop);
    in
    {
      options.ghost.apps = lib.mkOption {
        type = lib.types.attrsOf (lib.types.submodule {
          options = {
            package = lib.mkOption { type = lib.types.package; };
            command = lib.mkOption { type = lib.types.str; };
            desktop = lib.mkOption { type = lib.types.str; };
          };
        });
      };

      config = {
        ghost.apps = {
          terminal = {
            package = pkgs.ghostty;
            command = "ghostty";
            desktop = "com.mitchellh.ghostty.desktop";
          };
          browser = {
            package = pkgs.firefox;
            command = "firefox";
            desktop = "firefox.desktop";
          };
          fileManager = {
            package = inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default;
            command = "luciole";
            desktop = "dev.noctalia.luciole.desktop";
          };
          editor = {
            package = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.neomacs;
            command = "neomacs";
            desktop = "neomacs.desktop";
          };
          editor2 = {
            package = pkgs.micro;
            command = "ghostty -e micro"; # micro runs inside a terminal
            desktop = "micro.desktop";
          };
        };

        services.gvfs.enable = true; # Trash and network folders in Luciole

        environment.systemPackages = map (app: app.package) (lib.attrValues apps);

        xdg.mime.defaultApplications =
          open "browser" [ "text/html" "x-scheme-handler/http" "x-scheme-handler/https" ]
          // open "fileManager" [ "inode/directory" ]
          // open "editor" [ "text/plain" ];
      };
    };
}
