# Ladybird: packaged from the upstream Arch Linux package.
# One dendritic feature closure — the package (`perSystem.packages.ladybird`)
# lives right next to the NixOS and Home Manager aspects that install it.
{ inputs, ... }:
let
  version = "2026.52.1";

  ladybird = {
    stdenv,
    fetchurl,
    autoPatchelfHook,
    makeWrapper,
    lib,
    fontconfig,
    glib,
    libdrm,
    libglvnd,
    libpulseaudio,
    libxkbcommon,
    pipewire,
    vulkan-loader,
    wayland,
    xcbutil,
    xcbutilcursor,
    xcbutilimage,
    xcbutilkeysyms,
    xcbutilrenderutil,
    xcbutilwm,
    xorg,
    zlib,
    zstd,
    ...
  }:
    stdenv.mkDerivation {
      pname = "ladybird";
      inherit version;

      src = fetchurl {
        url = "https://pacman.ladybird.org/x86_64/ladybird-${version}-1-x86_64.pkg.tar.zst";
        sha256 = "sha256-uP8E8RRg9NLB+o7jTpthhSoop3I05hCzSCZWH/PbzCA=";
      };

      nativeBuildInputs = [ autoPatchelfHook makeWrapper zstd ];

      # Matches the upstream Arch package dependencies.
      buildInputs = [
        stdenv.cc.cc.lib
        fontconfig
        glib
        libdrm
        libglvnd
        libpulseaudio
        libxkbcommon
        pipewire
        vulkan-loader
        wayland
        xcbutil
        xcbutilcursor
        xcbutilimage
        xcbutilkeysyms
        xcbutilrenderutil
        xcbutilwm
        xorg.libX11
        xorg.libxcb
        zlib
      ];

      # Optional dlopen'd libraries that are not needed for normal browsing.
      autoPatchelfIgnoreMissingDeps = [ "libGLES_CM.so.1" "libsteam_api.so" ];

      dontConfigure = true;
      dontBuild = true;

      unpackPhase = ''
        runHook preUnpack
        tar -xf "$src"
        runHook postUnpack
      '';

      installPhase = ''
        runHook preInstall

        mkdir -p "$out" "$out/bin"
        cp -r opt/ladybird/. "$out/"
        cp -r usr/share/{applications,dbus-1,icons,licenses,metainfo} "$out/share/"

        # The binary finds its Qt plugins and Lagom resources relative to its
        # install prefix; point it at the Qt plugins bundled with the package.
        mv "$out/bin/ladybird" "$out/bin/.ladybird-unwrapped"
        makeWrapper "$out/bin/.ladybird-unwrapped" "$out/bin/ladybird" \
          --set QT_PLUGIN_PATH "$out/Qt6/plugins"

        substituteInPlace "$out/share/applications/org.ladybird.Ladybird.desktop" \
          --replace-fail "/opt/ladybird/bin/ladybird" "ladybird"
        substituteInPlace "$out/share/dbus-1/services/org.ladybird.Ladybird.service" \
          --replace-fail "/opt/ladybird/bin/ladybird" "ladybird"

        runHook postInstall
      '';

      meta = {
        description = "Ladybird — truly independent web browser";
        homepage = "https://ladybird.org";
        license = with lib.licenses; [ bsd2 lgpl21Plus lgpl3Only unicode-30 ];
        platforms = [ "x86_64-linux" ];
        mainProgram = "ladybird";
        sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
      };
    };
in
{
  perSystem = { pkgs, ... }: {
    packages.ladybird = pkgs.callPackage ladybird { };
  };

  flake.modules.nixos.ladybird = { pkgs, ... }: {
    environment.systemPackages = [
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.ladybird
    ];
  };

  flake.modules.homeManager.ladybird = { pkgs, ... }: {
    home.packages = [
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.ladybird
    ];
  };
}
