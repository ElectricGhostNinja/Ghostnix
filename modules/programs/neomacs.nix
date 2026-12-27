# NEO Emacs (neomacs): packaged from the upstream GitHub release tarball.
# One dendritic feature closure — the package (`perSystem.packages.neomacs`)
# lives right next to the NixOS aspect that installs it.
{ inputs, ... }:
let
  version = "0.0.23";
  releaseUrl = "https://github.com/eval-exec/neomacs/releases/download/v${version}";

  neomacs = {
    stdenv,
    fetchurl,
    autoPatchelfHook,
    makeWrapper,
    ncurses,
    glib,
    fontconfig,
    gst_all_1,
    zlib,
    dbus,
    gcc-unwrapped,
    wayland,
    libxkbcommon,
    vulkan-loader,
    libGL,
    libx11,
    libxcursor,
    libxi,
    libxrandr,
    lib,
    ...
  }:
    stdenv.mkDerivation {
      pname = "neomacs";
      inherit version;

      src = fetchurl {
        url = "${releaseUrl}/neomacs-${version}-x86_64-unknown-linux-gnu.tar.gz";
        sha256 = "25097521bd3182975804367be60d9657c061cfe9f8fc82973d2664a3b5686922";
      };

      sourceRoot = "neomacs-${version}-x86_64-unknown-linux-gnu";

      nativeBuildInputs = [ autoPatchelfHook makeWrapper ];
      buildInputs = [
        ncurses
        glib
        fontconfig
        gst_all_1.gstreamer
        gst_all_1.gst-plugins-base
        gst_all_1.gst-plugins-good
        zlib
        dbus
        gcc-unwrapped.lib
      ];

      # Loaded with dlopen at startup, so autoPatchelfHook can't detect them.
      runtimeDependencies = [
        wayland
        libxkbcommon
        vulkan-loader
        libGL
        libx11
        libxcursor
        libxi
        libxrandr
      ];

      installPhase = ''
        runHook preInstall

        mkdir -p "$out"
        cp -r bin libexec share "$out/"
        mkdir -p "$out/share/doc/neomacs"
        install -m644 COPYING README.md VERSION "$out/share/doc/neomacs/"

        # Neomacs resolves its lisp/etc trees relative to the launcher's
        # prefix, so keep the wrapper in $out/bin alongside the real binary.
        mv "$out/bin/neomacs" "$out/bin/.neomacs-unwrapped"
        makeWrapper "$out/bin/.neomacs-unwrapped" "$out/bin/neomacs" \
          --set GST_PLUGIN_PATH "${gst_all_1.gst-plugins-base}/lib/gstreamer-1.0:${gst_all_1.gst-plugins-good}/lib/gstreamer-1.0"

        runHook postInstall
      '';

      meta = {
        description = "NEO Emacs — Emacs rewritten in Rust with GPU acceleration";
        homepage = "https://github.com/eval-exec/neomacs";
        license = lib.licenses.gpl3Only;
        platforms = [ "x86_64-linux" ];
        mainProgram = "neomacs";
      };
    };
in
{
  perSystem = { pkgs, ... }: {
    packages.neomacs = pkgs.callPackage neomacs { };
  };

  flake.modules.nixos.neomacs = { pkgs, ... }: {
    environment.systemPackages = [
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.neomacs
    ];
  };

  # Editor config from github.com/ElectricGhostNinja/NeoSimple.
  # ~/.config/emacs stays writable for packages, history and custom.el.
  flake.modules.homeManager.neomacs = { lib, ... }: {
    xdg.configFile = {
      "emacs/init.el".source = "${inputs.neosimple}/init.el";
      "emacs/early-init.el".source = "${inputs.neosimple}/early-init.el";
    };

    # Copied once, not linked, so Noctalia or you can rewrite the theme.
    home.activation.neosimpleTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      theme="$HOME/.config/emacs/themes/noctalia-theme.el"
      if [ ! -e "$theme" ]; then
        run install -Dm644 ${inputs.neosimple}/themes/noctalia-theme.el "$theme"
      fi
    '';
  };
}
