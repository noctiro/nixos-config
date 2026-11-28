{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  alsa-lib,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  fontconfig,
  glib,
  gtk3,
  libdrm,
  libgbm,
  libglvnd,
  libnotify,
  libsecret,
  libx11,
  libxcb,
  libxcomposite,
  libxdamage,
  libxext,
  libxfixes,
  libxkbcommon,
  libxrandr,
  libxtst,
  nspr,
  nss,
  pango,
  systemd,
}:

let
  sources = {
    x86_64-linux = {
      arch = "x64";
      hash = "sha256-XqK5qoTytc3LmMt+lL09kt5IyWJUqYtSvy0fMKUtHRw=";
    };
    aarch64-linux = {
      arch = "arm64";
      hash = "sha256-p544FFW44dn04lOqNCMj4utNM+ogTn7C1R3NncehN9A=";
    };
  };
  source = sources.${stdenv.hostPlatform.system};
in
stdenv.mkDerivation (finalAttrs: {
  pname = "tabby-terminal";
  version = "1.0.238";

  src = fetchurl {
    url = "https://github.com/Eugeny/tabby/releases/download/v${finalAttrs.version}/tabby-${finalAttrs.version}-linux-${source.arch}.deb";
    inherit (source) hash;
  };

  nativeBuildInputs = [ autoPatchelfHook dpkg ];
  buildInputs = [
    alsa-lib
    at-spi2-core
    cairo
    cups
    dbus
    expat
    fontconfig
    glib
    gtk3
    libdrm
    libgbm
    libsecret
    libx11
    libxcb
    libxcomposite
    libxdamage
    libxext
    libxfixes
    libxkbcommon
    libxrandr
    nspr
    nss
    pango
    stdenv.cc.cc.lib
    systemd
  ];
  runtimeDependencies = [ libglvnd libnotify libxtst ];

  dontUnpack = true;
  dontStrip = true;

  installPhase = ''
    runHook preInstall

    dpkg-deb -x "$src" .
    mkdir -p "$out/bin" "$out/lib"
    mv opt/Tabby "$out/lib/tabby"
    mv usr/share "$out/share"
    ln -s ../lib/tabby/tabby "$out/bin/tabby"

    # Chromium uses the user namespace sandbox on NixOS.
    rm "$out/lib/tabby/chrome-sandbox"
    substituteInPlace "$out/share/applications/tabby.desktop" \
      --replace-fail '/opt/Tabby/tabby --no-sandbox' "$out/bin/tabby"
    find "$out/lib/tabby" -name '*.musl.node' -delete
    addAutoPatchelfSearchPath "$out/lib/tabby"

    runHook postInstall
  '';

  meta = {
    description = "Terminal emulator and SSH client";
    homepage = "https://tabby.sh/";
    license = lib.licenses.mit;
    mainProgram = "tabby";
    platforms = builtins.attrNames sources;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
