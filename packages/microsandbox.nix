{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
}:

let
  hashes = {
    x86_64-linux = "sha256-quK+xkiJDuiieP4GCYHCstrTEzAlKYYLDZJOxIet0S0=";
    aarch64-linux = "sha256-YzGynmE7OBthjXlp4kvT/MPRN+uvL5WwKdOLl+8wJ7k=";
  };
  firmwareVersion = "5.6.1";
  firmwareAbi = lib.versions.major firmwareVersion;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "microsandbox";
  version = "0.8.3";

  src = fetchurl {
    url = "https://github.com/superradcompany/microsandbox/releases/download/v${finalAttrs.version}/microsandbox-linux-${stdenv.hostPlatform.parsed.cpu.name}.tar.gz";
    hash = hashes.${stdenv.hostPlatform.system};
  };

  sourceRoot = ".";
  dontBuild = true;
  dontStrip = true;
  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ stdenv.cc.cc.lib ];
  # msb loads the bundled firmware with dlopen when starting a microVM.
  appendRunpaths = [ "$ORIGIN/../lib" ];

  installPhase = ''
    runHook preInstall

    install -Dm755 msb "$out/bin/msb"
    ln -s msb "$out/bin/microsandbox"
    install -Dm644 libkrunfw.so.${firmwareVersion} "$out/lib/libkrunfw.so.${firmwareVersion}"
    ln -s libkrunfw.so.${firmwareVersion} "$out/lib/libkrunfw.so.${firmwareAbi}"
    ln -s libkrunfw.so.${firmwareAbi} "$out/lib/libkrunfw.so"

    runHook postInstall
  '';

  meta = {
    description = "Local microVM runtime and CLI";
    homepage = "https://github.com/superradcompany/microsandbox";
    license = lib.licenses.asl20;
    mainProgram = "msb";
    platforms = builtins.attrNames hashes;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
