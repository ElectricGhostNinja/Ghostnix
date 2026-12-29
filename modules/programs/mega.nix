{
  flake.modules.homeManager.mega = {
    # MEGAsync is unfree: allow "megasync" in your nixpkgs config.
    # It also needs a system tray to show its icon.
    services.megasync.enable = true;
  };
}
