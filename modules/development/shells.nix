{ pkgs }:

let
  toolchain = import ./toolchain.nix { inherit pkgs; };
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
  openwrt = pkgs.mkShell (toolchain.openwrt // { name = "development-openwrt"; });
}
