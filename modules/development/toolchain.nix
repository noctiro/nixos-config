{ pkgs }:

let
  inherit (pkgs) lib;

  gccArchiveTools = pkgs.linkFarm "gcc-archive-tools" (map (tool: {
    name = "bin/${tool}";
    path = "${lib.getBin pkgs.stdenv.cc.cc}/bin/${tool}";
  }) [ "gcc-ar" "gcc-nm" "gcc-ranlib" ]);

  compilers = with pkgs; [
    stdenv.cc
    gccArchiveTools
    (lib.lowPrio clang)
    lld
    llvmPackages.llvm
    gdb
  ];

  archiveTools = with pkgs; [ file unzip wget which xxd zip zstd ];

  openwrtPackages = with pkgs; compilers ++ archiveTools ++ [
    (python3.withPackages (ps: with ps; [ cryptography pyelftools setuptools ]))
    perl

    # Build systems and source generators.
    autoconf
    automake
    bc
    bison
    bzip2
    ccache
    cmake
    flex
    gawk
    gettext
    gnumake
    help2man
    libtool
    meson
    ninja
    patch
    pkg-config
    quilt
    swig
    texinfo
    time

    # Source downloads.
    curl
    git
    mercurial
    openssh
    rsync
    subversion
    util-linux

    # Device trees, filesystems, and boot images.
    dtc
    e2fsprogs
    mtools
    mtdutils
    pahole
    ubootTools
  ];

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
  zulu = {
    defaultVersions = [ 25 21 17 8 ];

    forMajor = major:
      let
        version = toString major;
        name = "zulu${version}";
      in
      {
        inherit major name;
        package = pkgs.${name};
        homeVariable = "JAVA${version}_HOME";
      };
  };

  desktopPackages = with pkgs; compilers ++ archiveTools ++ [
    bun
    cmake
    fnm
    gnumake
    ninja
    nodejs_26
    openssh
    perl
    pkg-config
    (pnpm.override { nodejs-slim = nodejs-slim_26; })
    python3
    rustup
    uv
  ];

  javaPackagesFor = jdk: [
    (gradleFor jdk)
    (pkgs.maven.override { jdk_headless = jdk; })
  ];

  openwrt = {
    packages = openwrtPackages;
    buildInputs = with pkgs; [
      elfutils
      libbsd
      libxslt
      ncurses
      openssl
      xz
      zlib
      zlib.static
    ];
  };

  environmentVariables.UV_PYTHON_PREFERENCE = "system";
}
