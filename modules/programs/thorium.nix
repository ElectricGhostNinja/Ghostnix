# Thorium Browser: packaged from the upstream portable ZIP.
# One dendritic feature closure — the package (`perSystem.packages.thorium`)
# lives right next to the NixOS and Home Manager aspects that install it.
{ inputs, ... }:
let
  version = "159.0.8154.74";

  thorium = {
    stdenv,
    fetchurl,
    unzip,
    autoPatchelfHook,
    makeWrapper,
    lib,
    alsa-lib,
    at-spi2-atk,
    atk,
    cairo,
    cups,
    dbus,
    expat,
    glib,
    libGL,
    libX11,
    libXcomposite,
    libXdamage,
    libXext,
    libXfixes,
    libXrandr,
    libdrm,
    libgbm,
    libxcb,
    libxkbcommon,
    nspr,
    nss,
    pango,
    udev,
    ...
  }:
    stdenv.mkDerivation {
      pname = "thorium-browser";
      inherit version;

      src = fetchurl {
        url = "https://github.com/gz83/thorium/releases/download/M${version}/thorium-browser_${version}_AVX512.zip";
        sha256 = "sha256-2DGUfXPu1IuE0D/Du7dhe5N9StTCxLLRyU8QKZARodg=";
      };

      nativeBuildInputs = [ unzip autoPatchelfHook makeWrapper ];
      buildInputs = [
        stdenv.cc.cc.lib
        alsa-lib
        at-spi2-atk
        atk
        cairo
        cups
        dbus
        expat
        glib
        libGL
        libX11
        libXcomposite
        libXdamage
        libXext
        libXfixes
        libXrandr
        libdrm
        libgbm
        libxcb
        libxkbcommon
        nspr
        nss
        pango
        udev
      ];

      # Optional Qt integration shims (only used when embedding Chromium in Qt apps).
      autoPatchelfIgnoreMissingDeps = [
        "libQt5Core.so.5" "libQt5Gui.so.5" "libQt5Widgets.so.5"
        "libQt6Core.so.6" "libQt6Gui.so.6" "libQt6Widgets.so.6"
      ];

      dontConfigure = true;
      dontBuild = true;

      unpackPhase = ''
        runHook preUnpack
        unzip -q "$src"
        runHook postUnpack
      '';

      installPhase = ''
        runHook preInstall

        # Chromium resolves its .pak files, locales and CDMs relative to the
        # main binary, so keep the whole payload together under libexec.
        mkdir -p "$out/libexec/thorium" "$out/bin"
        cp -r . "$out/libexec/thorium/"

        makeWrapper "$out/libexec/thorium/thorium" "$out/bin/thorium" \
          --add-flags "--no-default-browser-check" \
          --set-default CHROME_DEVEL_SANDBOX "/run/wrappers/bin/thorium-sandbox"

        makeWrapper "$out/libexec/thorium/thorium_shell" "$out/bin/thorium-shell"

        mkdir -p "$out/share/applications" "$out/share/icons/hicolor/scalable/apps"
        install -m644 thorium.svg "$out/share/icons/hicolor/scalable/apps/thorium-browser.svg"

        cat > "$out/share/applications/thorium-browser.desktop" <<EOF
[Desktop Entry]
Version=1.0
Name=Thorium Browser
GenericName=Web Browser
Comment=Access the Internet
Exec=thorium --no-default-browser-check %U
StartupWMClass=thorium-browser
StartupNotify=true
Terminal=false
Icon=thorium-browser
Type=Application
Categories=Network;WebBrowser;
MimeType=application/pdf;application/xhtml+xml;application/xml;image/gif;image/jpeg;image/png;image/webp;text/html;text/xml;x-scheme-handler/http;x-scheme-handler/https;x-scheme-handler/ftp;
Actions=new-window;new-private-window;

[Desktop Action new-window]
Name=New Window
Exec=thorium

[Desktop Action new-private-window]
Name=New Incognito Window
Exec=thorium --incognito --no-default-browser-check %U
EOF

        runHook postInstall
      '';

      meta = {
        description = "Thorium Browser — optimized Chromium fork";
        homepage = "https://github.com/Alex313031/Thorium";
        license = lib.licenses.bsd3;
        platforms = [ "x86_64-linux" ];
        mainProgram = "thorium";
        sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
      };
    };
in
{
  perSystem = { pkgs, ... }: {
    packages.thorium = pkgs.callPackage thorium { };
  };

  flake.modules.nixos.thorium = { pkgs, ... }: {
    environment.systemPackages = [
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.thorium
    ];

    # Chromium's setuid sandbox helper, exposed through NixOS's wrappers.
    security.wrappers.thorium-sandbox = {
      source = "${inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.thorium}/libexec/thorium/chrome-sandbox";
      setuid = true;
      owner = "root";
      group = "root";
      permissions = "u+rx,g+rx,o+rx";
    };
  };

  flake.modules.homeManager.thorium = { pkgs, ... }: {
    home.packages = [
      inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.thorium
    ];
  };
}
