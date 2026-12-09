{ pkgs }:

let
  inherit (pkgs) lib;

  gccArchiveTools = pkgs.linkFarm "gcc-archive-tools" (map (tool: {
    name = "bin/${tool}";
    path = "${lib.getBin pkgs.stdenv.cc.cc}/bin/${tool}";
  }) [ "gcc-ar" "gcc-nm" "gcc-ranlib" ]);

  gradleFor = jdk:
    let
      # Gradle 9 requires Java 17 or newer to run.
      gradle = if lib.versionOlder (lib.getVersion jdk) "17"
        then pkgs.gradle_8-unwrapped
        else pkgs.gradle_9-unwrapped;
    in
    gradle.override { java = jdk; };
in
{
  buildTools = with pkgs; [
    stdenv.cc
    gccArchiveTools
    (lib.lowPrio clang)
    lld
    llvmPackages.llvm
    gdb

    file
    unzip
    wget
    which
    xxd
    zip
    zstd
  ];

  zulu = {
    defaultVersions = [ 25 21 17 8 ];

    forMajor = major:
      let
        version = toString major;
        name = "zulu${version}";
      in
      {
        inherit major name;
        # Older Zulu releases pull in GTK 2 for the optional Swing GTK theme.
        package = if major < 17
          then pkgs.${name}.override { gtkSupport = false; }
          else pkgs.${name};
        homeVariable = "JAVA${version}_HOME";
      };
  };

  javaPackagesFor = jdk: [
    (gradleFor jdk)
    (pkgs.maven.override { jdk_headless = jdk; })
  ];
}
