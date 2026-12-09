{ device, ... }:

(import ../../lib/btrfs-luks.nix).mkDisko {
  inherit device;
  # Keep in sync with ./default.nix.
  mapperName = "nbook-root";
}
