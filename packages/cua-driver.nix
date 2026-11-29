{ lib, stdenv, upstream, autoPatchelfHook, libx11, libxi, libxkbcommon, libei, pipewire }:

stdenv.mkDerivation {
  inherit (upstream) pname version srcs;
  sourceRoot = ".";
  dontBuild = true;
  nativeBuildInputs = [ autoPatchelfHook ];
  buildInputs = [ libx11 libxi libxkbcommon stdenv.cc.cc.lib ];
  # The native Wayland backend opens libei and PipeWire with dlopen.
  runtimeDependencies = [ libei pipewire ];
  installPhase = ''
    runHook preInstall
    install -Dm755 -t "$out/bin" cua-driver cua-cursor-theme
    runHook postInstall
  '';
  meta = {
    description = "Desktop automation driver for Computer Use";
    homepage = "https://github.com/trycua/cua";
    license = lib.licenses.mit;
    mainProgram = "cua-driver";
    platforms = [ "x86_64-linux" "aarch64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
