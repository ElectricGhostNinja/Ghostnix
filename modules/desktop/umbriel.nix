# Umbriel compositor with the Noctalia shell.
# `programs.umbriel` adds an `Umbriel` entry to SDDM's session chooser.
# Apps live in default-apps.nix, keys in keybinds.nix.
{ inputs, ... }:
{
  flake.modules.nixos.umbriel = { config, lib, pkgs, ... }:
  let
    umbrielPackage = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.umbriel;
    # Stock config minus "tap Super for the launcher", which gets in the way
    # of other Super shortcuts. The launcher is bound in keybinds.nix.
    stockConfig = pkgs.runCommand "umbriel-stock.toml" { } ''
      substitute ${config.programs.umbriel.package}/share/umbriel/config.toml $out \
        --replace-fail '"Mod" = "spawn noctalia msg panel-toggle launcher"' ""
    '';
  in
  {
    imports = [ inputs.self.modules.nixos.default-apps ];

    options.ghost.desktop.umbriel.enable = lib.mkEnableOption "the Umbriel compositor";

    options.ghost.keybinds = lib.mkOption {
      type = lib.types.attrsOf lib.types.anything;
      default = { };
    };

    config = lib.mkIf config.ghost.desktop.umbriel.enable {
      programs.umbriel.enable = true;
      programs.umbriel.package = umbrielPackage;
      environment.systemPackages = [ pkgs.noctalia ];
      services.gnome.gnome-keyring.enable = true;
      security.pam.services.sddm.enableGnomeKeyring = true;

      # Stock config first, then our settings on top.
      # A ~/.config/umbriel/config.toml would replace this whole file.
      environment.etc."xdg/umbriel/config.toml".source =
        (pkgs.formats.toml { }).generate "umbriel-config.toml" {
          include = {
            files = [ "${stockConfig}" ];
            optional.files = [ "~/.config/umbriel/noctalia.toml" ];
          };
          general.autostart = [ "noctalia" ];
          keybinds = config.ghost.keybinds;
          # Let X11/XWayland apps (e.g. Steam virtual controller via XTest)
          # control the desktop without the per-session permission prompt.
          input.x11_input_allow = true;
          input.keyboard.options = "ctrl:nocaps";
          input.keyboard.layout = "us";
        };

      # Noctalia shell defaults (~/.config/noctalia/config.toml overrides).
      environment.etc."xdg/noctalia/config.toml".source =
        (pkgs.formats.toml { }).generate "noctalia-config.toml" {
          widget.clock.format = "{:%-I:%M %p}";
        };
    };
  };
}
