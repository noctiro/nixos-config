{ bash, dockerTools, fetchurl, gitMinimal, python3 }:

let
  version = "3.22.8";
  rootfs = fetchurl {
    url = "https://dl-cdn.alpinelinux.org/alpine/v3.22/releases/x86_64/alpine-minirootfs-${version}-x86_64.tar.gz";
    hash = "sha256-LX9Gr5t+hq1k6+uj/pt1ti3VslnnCK+yqyEmj2J2luU=";
  };
in
dockerTools.buildImage {
  name = "hermes-alpine";
  tag = version;
  compressor = "none"; # msb image load consumes an uncompressed archive.
  extraCommands = ''
    tar -xzf ${rootfs} --no-same-owner
    ln -s ${bash}/bin/bash bin/bash
    ln -s ${python3}/bin/python3 usr/bin/python3
    ln -s ${gitMinimal}/bin/git usr/bin/git
  '';
  config.Cmd = [ "/bin/sh" ];
}
