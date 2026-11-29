{ lib, importNpmLock, nodejs, makeWrapper, patchelf, stdenv, microsandbox }:

let
  lock = lib.importJSON ./package-lock.json;
in
importNpmLock.buildNodeModules {
  inherit nodejs;
  package = lock.packages."";
  packageLock = lock;
  derivationArgs = {
    pname = "microsandbox-mcp";
    version = lock.packages."node_modules/microsandbox-mcp".version;
    nativeBuildInputs = [ makeWrapper patchelf ];
    postInstall = ''
      native="$out/node_modules/@superradcompany/microsandbox-linux-x64-gnu"
      rm -r "$native/bin" "$native/lib"
      ln -s ${microsandbox}/bin "$native/bin"
      ln -s ${microsandbox}/lib "$native/lib"
      patchelf --set-rpath ${lib.makeLibraryPath [ stdenv.cc.cc.lib ]} "$native/microsandbox.linux-x64-gnu.node"
      makeWrapper ${nodejs}/bin/node "$out/bin/microsandbox-mcp" \
        --add-flags "$out/node_modules/microsandbox-mcp/bin/microsandbox-mcp.js" \
        --set MSB_PATH ${microsandbox}/bin/msb \
        --set MSB_LIBKRUNFW_PATH ${microsandbox}/lib/libkrunfw.so
    '';
    meta = {
      description = "Official MCP server for managing Microsandbox microVMs";
      homepage = "https://github.com/superradcompany/microsandbox-mcp";
      license = lib.licenses.asl20;
      mainProgram = "microsandbox-mcp";
      platforms = [ "x86_64-linux" ];
    };
  };
}
