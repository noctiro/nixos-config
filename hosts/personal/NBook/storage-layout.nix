{
  mapperName = "nbook-root";
  btrfsMountOptions = [ "compress=zstd:3" "nodiscard" "noatime" ];
  subvolumes = {
    "@" = "/";
    "@home" = "/home";
  };
  esp = {
    format = "vfat";
    mountpoint = "/boot";
    mountOptions = [ "umask=0077" ];
  };
}
