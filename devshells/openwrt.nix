{ pkgs, buildTools }:

pkgs.mkShell {
  name = "development-openwrt";
  packages = with pkgs; buildTools ++ [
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
}
