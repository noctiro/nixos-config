{ pkgs }:

let
  toolchain = import ../packages/toolchain.nix { inherit pkgs; };
  jdks = map toolchain.zulu.forMajor toolchain.zulu.defaultVersions;
  shells = map (jdk:
    pkgs.lib.nameValuePair jdk.name (pkgs.mkShell {
      name = "development-${jdk.name}";
      packages = [ jdk.package ] ++ toolchain.javaPackagesFor jdk.package;
      JAVA_HOME = jdk.package.home;
    })
  ) jdks;
in
builtins.listToAttrs shells // {
  default = (builtins.head shells).value;
  openwrt = import ./openwrt.nix {
    inherit pkgs;
    inherit (toolchain) buildTools;
  };
}
