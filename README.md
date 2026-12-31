# Ghostnix

A **dendritic** NixOS configuration for the `nixos` desktop (user `ghost`,
KDE Plasma 6, COSMIC and Umbriel, btrfs, systemd-boot).

## What "dendritic" means here

Dendritic Nix is an aspect-oriented pattern built on `flake-parts` and
`import-tree`:

- `flake.nix` is a thin root: inputs plus one `mkFlake` call over `./modules`.
  It never changes when you add features.
- **Every `.nix` file under `modules/` is a flake-parts module**, auto-loaded
  recursively by `import-tree`. There is no manual import list to maintain.
- Each file implements one *feature* (a cross-cutting concern) via
  `flake.modules.<class>.<aspect>` — for example, `programs/browser.nix`
  defines both the `nixos` and `homeManager` aspects for Firefox.
- *Hosts* and *system types* are thin aspects whose `imports` list composes
  other aspects. Enabling a feature is adding one import; disabling it is
  removing one import (or prefixing its file/directory with `_`, which makes
  `import-tree` skip it).

```
flake.nix
modules/
├── nix/                     # flake-parts registry, mkNixos helper, Nix settings
│   └── tools/home-manager.nix
├── system/
│   ├── system-types/        # system-cli → system-desktop inheritance
│   ├── settings/            # boot, locale, networking, nix-ld
│   └── hardware/            # ghost (kernel modules), disko-ghost (disks), amd-gpu
├── services/                # audio, printing, jellyfin, optional ssh
├── desktop/                 # login, kde-plasma, cosmic, umbriel, default apps, keybinds
├── programs/                # browser, neomacs, gnome-disk-utility, ghost-tools, gaming, shell, lazygit
├── users/                   # ghost: account + Home Manager environment
└── hosts/                   # nixos host = thin feature composition
```

## Available outputs

```sh
nix flake show
nix eval .#modules.nixos --apply builtins.attrNames --json
nix eval .#modules.homeManager --apply builtins.attrNames --json
```

- `nixosConfigurations.nixos` — the desktop system
- `checks.x86_64-linux."ghostnix:nixos"` — the system toplevel derivation
- `modules.nixos.*` / `modules.homeManager.*` — aspect registry

## Adding a feature

1. Create `modules/<category>/<capability>.nix` returning
   `{ flake.modules.nixos.<aspect> = { ... }; }` (and optionally a
   `flake.modules.homeManager.<aspect>` block for user-level config).
2. Add `inputs.self.modules.nixos.<aspect>` to the appropriate system type in
   `modules/system/system-types/` or to `modules/hosts/nixos.nix`.

## Desktop switches

Set `ghost.desktop.{plasma,cosmic,umbriel}.enable` in `modules/hosts/nixos.nix`,
rebuild, then pick a session on the SDDM login screen. At least one must be on.

`desktop/umbriel.nix` adds Umbriel to the SDDM session chooser, autostarts
Noctalia in it, and uses Ghostty as its terminal.

`programs/neomacs.nix` packages NEO Emacs 0.0.23 from the upstream Linux
tarball (with `autoPatchelfHook` for its shared libraries) and exposes both
`packages.neomacs` via `perSystem` and the `nixos.neomacs` aspect.

`services/jellyfin.nix` is enabled on the desktop via `system-desktop.nix`
(web UI on port 8096, firewall opened). To enable VAAPI hardware transcoding,
uncomment the `hardwareAcceleration` block in that file.

`services/ssh.nix` is included but intentionally **not** imported by the host.
To enable SSH, add `inputs.self.modules.nixos.ssh` to `modules/hosts/nixos.nix`
and `inputs.self.modules.homeManager.ssh` to `modules/users/ghost.nix`.

`programs/lazygit.nix` bundles lazygit with its config, so it also runs on
other x86_64 Linux machines with flakes enabled: `nix run .#lazygit`.

## Using it on this machine

The flake is validated against the same `nixpkgs` revision as the installed
system (`nixos-26.11`). To switch the running NixOS installation over to it
(as root):

```sh
sudo nixos-rebuild switch --flake /home/ghost/Ghostnix#nixos
```

Optionally, make `/etc/nixos` a thin flake wrapper so `nixos-rebuild` works
without `--flake` arguments. Put this in `/etc/nixos/flake.nix`:

```nix
{
  inputs.ghostnix.url = "path:/home/ghost/Ghostnix";

  outputs = { ghostnix, ... }: {
    nixosConfigurations.nixos = ghostnix.nixosConfigurations.nixos;
  };
}
```

Then `sudo nixos-rebuild switch --flake /etc/nixos#nixos` (or
`sudo nixos-rebuild switch` when `/etc/nixos/flake.nix` is detected).
Set the user password with `sudo passwd ghost` if it isn't set yet.

Build a generation without activating it:

```sh
nix build .#nixosConfigurations.nixos.config.system.build.toplevel
```
