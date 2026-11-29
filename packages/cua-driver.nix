{ lib, stdenv, fetchurl, autoPatchelfHook, libx11, libxi, libxkbcommon, libei, pipewire, release }:

let
  targets = { x86_64-linux = "linux-x64"; aarch64-linux = "linux-arm64"; };
  artifact = release.artifacts.${targets.${stdenv.hostPlatform.system}};
in
stdenv.mkDerivation {
  pname = "cua-driver";
  inherit (release) version;
  src = fetchurl { inherit (artifact) url sha256; };
  sourceRoot = ".";
  dontBuild = true;
  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ libx11 libxi libxkbcommon stdenv.cc.cc.lib ];
  # The native Wayland backend opens libei and PipeWire with dlopen.
  runtimeDependencies = [ libei pipewire ];
  installPhase = ''
    runHook preInstall
    install -Dm755 cua-driver -t "$out/bin"
    install -Dm755 cua-cursor-theme -t "$out/bin"
    runHook postInstall
  '';
  meta = {
    description = "Desktop automation driver for Computer Use";
    homepage = "https://github.com/trycua/cua";
    license = lib.licenses.mit;
    mainProgram = "cua-driver";
    platforms = builtins.attrNames targets;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
