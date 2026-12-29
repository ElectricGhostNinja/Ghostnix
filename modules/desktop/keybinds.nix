# YOUR UMBRIEL KEYBINDS. These override or add to Umbriel's stock ones.
# `Mod` is the Super key.
{ ... }:
{
  flake.modules.nixos.umbriel = { config, ... }:
    let
      apps = config.ghost.apps;
      launch = app: { action = "spawn ${apps.${app}.command}"; repeat = false; };
    in
    {
      ghost.keybinds = {
        "Mod+Space" = { action = "spawn noctalia msg panel-toggle launcher"; repeat = false; };
        "Mod+S" = "scratchpad-toggle"; # was Mod+Space
        "Mod+Return" = launch "terminal";
        "Mod+B" = launch "browser";
        "Mod+F" = launch "fileManager";
        "Mod+Ctrl+F" = { action = "spawn ghostty -e spf"; repeat = false; };
        "Mod+T" = launch "editor";
        "Mod+Shift+T" = launch "editor2";

        # Stock actions moved off Mod+T, Mod+Shift+T and Mod+F.
        "Mod+Shift+V" = { action = "window-focus-switch-floating"; repeat = false; };
        "Mod+V" = { action = "window-toggle-floating"; repeat = false; };
        "Mod+Shift+F" = { action = "window-toggle-fullscreen"; repeat = false; };
      };
    };
}
